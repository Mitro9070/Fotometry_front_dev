global
{
	str DefaultFont "&DefaultFont";
}

prototype fonts
{
  int   SelectFont( int parent, str &fontname, int &fontsize,
            int &fontweight, int &charset, int &ptsize,
            int fixed, int ansi,
            str title, str helplink );
}
