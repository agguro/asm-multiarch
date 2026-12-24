MODULE := cgi
SOURCES := environment.s post.s
EXPORTS := cgi_lookup cgi_read_post
PROBE := yes
include ../../common/support.mk
test:
	timeout 5 python3 -BE test.py $(DIR)/probe
