#!/usr/bin/env python3
"""Unit and stdio protocol tests for mcp/mybiz_research_mcp.py (Python 3.9+ stdlib)."""

from __future__ import annotations

import json
import os
import subprocess
import sys
import unittest
import urllib.error
from unittest import mock

MCP_DIR = os.path.dirname(os.path.abspath(__file__))
if MCP_DIR not in sys.path:
    sys.path.insert(0, MCP_DIR)

import mybiz_research_mcp as srv  # noqa: E402

SCRIPT = os.path.join(MCP_DIR, "mybiz_research_mcp.py")


class TestHelpers(unittest.TestCase):
    def test_reconstruct_openalex_abstract(self):
        inv = {"Hello": [0], "evidence": [1, 3], "based": [2]}
        self.assertEqual(srv.reconstruct_openalex_abstract(inv), "Hello evidence based evidence")
        self.assertEqual(srv.reconstruct_openalex_abstract(None), "")

    def test_normalize_doi(self):
        self.assertEqual(srv.normalize_doi("https://doi.org/10.1145/3313831.3376301"), "10.1145/3313831.3376301")
        self.assertEqual(srv.normalize_doi("doi: 10.1000/xyz123."), "10.1000/xyz123")
        with self.assertRaises(ValueError):
            srv.normalize_doi("not-a-doi")

    def test_html_to_markdown(self):
        sample = """
        <html><head><title>Pricing Page</title><style>body{color:red}</style></head>
        <body>
          <script>alert('ignore me')</script>
          <h1>Plans</h1>
          <p>Pro costs $49/mo. See <a href="https://example.com/docs">Docs</a>.</p>
          <ul><li>Feature A</li><li>Feature B</li></ul>
        </body></html>
        """
        title, md = srv.html_to_markdown(sample)
        self.assertEqual(title, "Pricing Page")
        self.assertIn("# Plans", md)
        self.assertIn("[Docs](https://example.com/docs)", md)
        self.assertIn("- Feature A", md)
        self.assertNotIn("alert", md)
        self.assertNotIn("color:red", md)


class TestSSRFProtection(unittest.TestCase):
    def test_blocks_unsafe_schemes_creds_and_private_ips(self):
        blocked = [
            "file:///etc/passwd",
            "ftp://example.com/file",
            "https://user:pass@example.com/",
            "http://localhost:8080/admin",
            "http://127.0.0.1/secret",
            "http://169.254.169.254/latest/meta-data/",
            "http://10.0.0.1/",
            "http://192.168.1.1/",
            "http://[::1]/",
        ]
        for url in blocked:
            with self.subTest(url=url):
                with self.assertRaises(ValueError):
                    srv.validate_public_url(url)


class TestMockedTools(unittest.TestCase):
    @mock.patch.object(srv, "_http_get_json")
    def test_search_academic_papers(self, mock_get):
        mock_get.return_value = {
            "meta": {"count": 1},
            "results": [
                {
                    "display_name": "Empirical Study of Churn",
                    "publication_year": 2024,
                    "cited_by_count": 42,
                    "doi": "https://doi.org/10.1145/12345",
                    "authorships": [{"author": {"display_name": "Jane Researcher"}}],
                    "primary_location": {
                        "landing_page_url": "https://dl.acm.org/doi/10.1145/12345",
                        "source": {"display_name": "CHI"},
                    },
                    "open_access": {"is_oa": True, "oa_url": "https://arxiv.org/pdf/1234"},
                    "abstract_inverted_index": {"Churn": [0], "matters.": [1]},
                }
            ],
        }
        out = srv.tool_search_academic_papers({"query": "churn", "from_year": 2020, "min_citations": 10})
        self.assertEqual(out["returned"], 1)
        self.assertEqual(out["papers"][0]["venue"], "CHI")
        self.assertEqual(out["papers"][0]["abstract"], "Churn matters.")

    @mock.patch.object(srv, "_http_get_json")
    def test_verify_doi_found_and_404(self, mock_get):
        mock_get.return_value = {
            "message": {
                "title": ["Real Paper Title"],
                "author": [{"given": "Ada", "family": "Lovelace"}],
                "published-print": {"date-parts": [[2023]]},
                "container-title": ["IEEE Software"],
                "type": "journal-article",
                "is-referenced-by-count": 15,
            }
        }
        res = srv.tool_verify_doi({"doi": "10.1109/MS.2023.0001"})
        self.assertTrue(res["verified"])
        self.assertEqual(res["year"], 2023)
        self.assertEqual(res["authors"], ["Ada Lovelace"])

        mock_get.side_effect = urllib.error.HTTPError("https://api.crossref.org/works/10.1109/nope", 404, "Not Found", {}, None)
        res_404 = srv.tool_verify_doi({"doi": "10.1109/nope"})
        self.assertFalse(res_404["verified"])

    @mock.patch.object(srv, "_http_get_json")
    def test_search_hackernews(self, mock_get):
        mock_get.return_value = {
            "hits": [
                {
                    "objectID": "999",
                    "title": "Why we ditched Jira",
                    "author": "pg",
                    "points": 120,
                    "num_comments": 85,
                    "created_at": "2025-01-01T00:00:00Z",
                    "url": "https://example.com/jira",
                }
            ]
        }
        res = srv.tool_search_hackernews({"query": "jira", "min_points": 50})
        self.assertEqual(res["returned"], 1)
        self.assertEqual(res["items"][0]["hn_url"], "https://news.ycombinator.com/item?id=999")

    @mock.patch.object(srv, "_http_get")
    @mock.patch.object(srv, "_http_get_json")
    def test_search_reddit_rss_fallback(self, mock_json, mock_raw):
        mock_json.side_effect = urllib.error.HTTPError("https://www.reddit.com/search.json", 429, "Too Many Requests", {}, None)
        rss_xml = b"""<?xml version="1.0" encoding="UTF-8"?>
        <feed xmlns="http://www.w3.org/2005/Atom">
          <entry>
            <title>Manual invoice pain</title>
            <link href="https://www.reddit.com/r/SaaS/comments/abc/manual_invoice_pain/"/>
            <author><name>/u/founder1</name></author>
            <updated>2025-05-01T12:00:00+00:00</updated>
            <category term="SaaS"/>
            <content type="html">&lt;p&gt;We spend 4 hours weekly on spreadsheets.&lt;/p&gt;</content>
          </entry>
        </feed>"""
        mock_raw.return_value = (rss_xml, "application/atom+xml", "https://www.reddit.com/r/SaaS/search.rss")
        res = srv.tool_search_reddit_public({"query": "invoice", "subreddit": "SaaS"})
        self.assertEqual(res["source_method"], "rss_fallback")
        self.assertEqual(res["returned"], 1)
        self.assertIn("spreadsheets", res["posts"][0]["selftext_excerpt"])


class TestStdioProtocol(unittest.TestCase):
    def test_initialize_ping_and_tools_list_over_stdio(self):
        requests = [
            {"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {"protocolVersion": "2025-03-26", "capabilities": {}, "clientInfo": {"name": "test", "version": "1.0"}}},
            {"jsonrpc": "2.0", "method": "notifications/initialized"},
            {"jsonrpc": "2.0", "id": 2, "method": "ping"},
            {"jsonrpc": "2.0", "id": 3, "method": "tools/list"},
            {"jsonrpc": "2.0", "id": 4, "method": "unknown/method"},
            {"jsonrpc": "2.0", "id": 5, "method": "tools/call", "params": {"name": "fetch_webpage_markdown", "arguments": {"url": "http://127.0.0.1/blocked"}}},
        ]
        stdin_payload = "\n".join(json.dumps(r) for r in requests) + "\n"
        proc = subprocess.run(
            [sys.executable, SCRIPT],
            input=stdin_payload,
            capture_output=True,
            text=True,
            timeout=10,
        )
        self.assertEqual(proc.returncode, 0, f"stderr: {proc.stderr}")
        lines = [json.loads(line) for line in proc.stdout.strip().splitlines() if line.strip()]
        # 5 responses (notification produces no response)
        self.assertEqual(len(lines), 5)

        self.assertEqual(lines[0]["id"], 1)
        self.assertEqual(lines[0]["result"]["protocolVersion"], "2025-03-26")
        self.assertEqual(lines[0]["result"]["serverInfo"]["name"], "mybiz-research-core")

        self.assertEqual(lines[1]["id"], 2)
        self.assertEqual(lines[1]["result"], {})

        tool_names = [t["name"] for t in lines[2]["result"]["tools"]]
        self.assertEqual(
            tool_names,
            [
                "search_academic_papers",
                "verify_doi",
                "search_hackernews",
                "search_reddit_public",
                "fetch_webpage_markdown",
            ],
        )

        self.assertEqual(lines[3]["error"]["code"], -32601)
        self.assertTrue(lines[4]["result"]["isError"])
        self.assertIn("Blocked", lines[4]["result"]["content"][0]["text"])


if __name__ == "__main__":
    unittest.main()
