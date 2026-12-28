#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show:oni-academic-defaults
  let g(key)=meta.at(key,default:"")
  let s(key)=slots.at(key,default:[])
  let song=zh-serif+latin-serif
  let hei=zh-sans+latin-serif
  let kai=zh-kai+latin-serif
  let authors=if meta.is_blind{()}else{meta.authors}
  let funding=if meta.is_blind{""}else{g("funding")}
  let pitch=23.4pt
  let lg(sz)=pitch - sz
  let centered(body,font,size)=align(center,block(width:100%,sticky:true,{
    set text(font:font,size:size)
    set par(first-line-indent:0pt,leading:lg(size),spacing:lg(size),justify:false)
    body
  }))
  let field(name,body,font:kai)=block(width:100%,{
    set text(font:font,size:10.5pt)
    set par(first-line-indent:0pt,leading:lg(10.5pt),spacing:lg(10.5pt),justify:true)
    h(21pt)
    if font==kai{text(name,font:song,weight:"bold")}else{name}
    body
  })
  set footnote.entry(indent:0pt,gap:6pt,clearance:7pt)
  show footnote.entry:set text(font:song,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:8.8pt,spacing:8.8pt,justify:true)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none,numbering:none)
  set text(font:song,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:22pt,all:true),leading:lg(11pt),spacing:lg(11pt),justify:true)
  centered([#meta.title#if funding!=""{footnote(numbering:_=>"*",funding)}],hei,22pt)
  if authors.len()>0{
    v(14pt);centered(authors.map(a=>box([
      #a.name#if g("corresponding_author")==a.name{[（通信作者）]}
    ])).join([　]),kai,14pt)
  }
  if funding!=""{counter(footnote).update(0)}
  if s("abstract")!=[]{v(21pt);field("[摘 要] ",s("abstract"))}
  if meta.keywords_list.len()>0{field("[关键词] ",meta.keywords_list.join("；"))}
  if not meta.is_blind and s("biography")!=[]{field("[作者简介] ",s("biography"))}
  if s("abstract")!=[]{v(20pt)}
  let marks=("一、","（一）","1.","（1）")
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering(marks.at(calc.min(4,n.len())-1),n.last())
  })
  show heading:hh=>{
    let hfont=if hh.level==1{hei}else if hh.level==2{kai}else{song}
    let mark=if hh.numbering!=none{context counter(heading).display(hh.numbering)}else{[]}
    block(width:100%,above:lg(11pt),below:lg(11pt),sticky:true,{
      set par(first-line-indent:0pt,leading:lg(11pt),spacing:lg(11pt))
      text(font:hfont,size:11pt,[#h(22pt)#mark#hh.body])
    })
  }
  set figure(gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:none,inset:(x:2.5pt,y:2.5pt),align:center)
  show table:set text(size:9.5pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show table:t=>{
    let hh=t.children.at(0,default:none)
    if hh!=none and hh.func()==table.header and not t.children.any(c=>c.func()==table.hline){
      table(columns:t.columns,table.header(table.hline(stroke:1pt),..hh.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  set math.equation(numbering:"（1）",number-align:right)
  slots.body
  if s("appendix")!=[]{render-appendix(s("appendix"))}
  if not meta.is_blind and s("acknowledgements")!=[]{heading(numbering:none)[致谢];s("acknowledgements")}
  if slots.bibliography!=none and slots.bibliography!=[]{
    block(width:100%,above:lg(12pt),below:lg(12pt),sticky:true,{
      set par(first-line-indent:0pt)
      [#h(24pt)#text(font:hei,size:12pt)[参考文献：]]
    })
    render-bib(slots.bibliography,size:10.5pt,leading:lg(10.5pt),entry-spacing:lg(10.5pt))
  }
  if g("title_en")!="" or s("abstract-en")!=[]{
    v(21pt)
    if g("title_en")!=""{centered(g("title_en"),latin-serif,18pt)}
    let en=authors.filter(a=>a.at("name_en",default:"")!="").map(a=>box(a.name_en))
    if en.len()>0{v(13pt);centered(en.join([　]),latin-serif,14pt)}
    if s("abstract-en")!=[]{field("Abstract: ",s("abstract-en"),font:latin-serif)}
    if meta.at("keywords_en_list",default:()).len()>0{field("Key words: ",meta.keywords_en_list.join("; "),font:latin-serif)}
    if not meta.is_blind and g("author_bio_en")!=""{field("Author: ",g("author_bio_en"),font:latin-serif)}
  }
}
