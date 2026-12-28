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
  show: oni-academic-defaults
  show: oni-caption-en-above
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let ok(x)=x not in (none,[],[ ],"",())
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let units=authors.map(a=>a.affiliation_list).flatten().filter(u=>ok(u.name)).dedup(key:u=>u.name)
  let all=authors.map(a=>a.affiliation_list).flatten()
  let no(u)=str(units.position(x=>x.name==u.name)+1)
  let english(u)=all.find(x=>x.name==u.name and ok(x.at("name_en",default:none)))
  let names(en:false)=authors.filter(a=>not en or ok(a.at("name_en",default:none))).map(a=>{
    let ids=a.affiliation_list.filter(u=>ok(u.name)).dedup(key:u=>u.name).map(no)
    [#if en{a.name_en}else{a.name}#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }).join(if en{", "}else{"，"})
  let affiliations(en:false)=units.filter(u=>not en or english(u)!=none).map(u=>[
    #if units.len()>1{[#no(u). ]}#if en{english(u).name_en}else{u.name}
  ]).join("; ")
  let row(c,size:9pt,pitch:13pt,font:zh-serif,weight:"regular",style:"normal",pos:left,above:0pt,below:0pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:56.7pt,top:75pt,bottom:72pt),header:line(length:100%,stroke:.5pt),
    numbering:"1",number-align:right+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:20.7pt,spacing:20.7pt,justify:true)
  set footnote.entry(indent:0pt,gap:2pt,clearance:8pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  let contact=if ok(g("corresponding")){g("corresponding")}else{
    authors.filter(a=>a.at("corresponding",default:false)).map(a=>[#a.name#if ok(a.at("email",default:none)){[，E-mail: #a.email]}]).join("；")
  }
  let notes=(
    if ok(g("received_date")){[收稿日期：#g("received_date")]},
    if named and ok(g("funding")){[基金项目：#g("funding")]},
    if named and ok(g("author_bio")){[作者简介：#g("author_bio")]},
    if named and ok(contact){[\*通讯作者：#contact]}
  ).filter(ok)
  row([#meta.title#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],size:22pt,pitch:28pt,weight:"bold",pos:center,below:22pt,sticky:true)
  if notes.len()>0{counter(footnote).update(0)}
  if authors.len()>0{row(names(),size:10.5pt,pitch:15pt,font:zh-kai,pos:center,below:18pt,sticky:true)}
  if units.len()>0{row([(#affiliations())],size:9pt,pitch:13pt,pos:center,below:17pt,sticky:true)}
  if ok(s("abstract")){row([#strong[摘 要：]#s("abstract")],above:3pt,below:8pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],below:8pt)}
  if ok(g("classification")) or ok(g("document_code")) or ok(g("article_number")){
    row([#if ok(g("classification")){[#strong[中图分类号：]#g("classification") ]}#if ok(g("document_code")){[#strong[文献标识码：]#g("document_code") ]}#if ok(g("article_number")){[#strong[文章编号：]#g("article_number")]}],below:8pt)
  }
  if ok(g("title_en")){row(g("title_en"),size:10.5pt,pitch:14pt,font:latin-serif,weight:"bold",pos:center,above:8pt,below:8pt,sticky:true)}
  if authors.any(a=>ok(a.at("name_en",default:none))){row(names(en:true),font:latin-serif,pos:center,below:4pt,sticky:true)}
  if units.any(u=>english(u)!=none){row([(#affiliations(en:true))],font:latin-serif,style:"italic",pos:center,below:8pt,sticky:true)}
  if ok(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,below:8pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,below:10pt)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-fangsong,size:14pt,weight:"regular")
  show heading.where(level:3):set text(font:zh-kai,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false,leading:20.7pt,spacing:20.7pt)
  show heading:set block(sticky:true,above:8pt,below:8pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure:set block(above:10pt,below:10pt)
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:center+top,inset:(x:3pt,y:2pt))
  show table:set text(font:zh-serif,size:7.5pt,weight:"regular")
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  if ok(s("body")){
    show heading.where(level:1):h=>if h.body in ([引言],[前言],[绪论],[Introduction]){counter(heading).update(0)}else{h}
    s("body")
  }
  if ok(s("appendix")){render-appendix(s("appendix"))}
  if named and ok(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if ok(s("bibliography")){
    block(sticky:true,above:10pt,below:8pt)[#text(size:10.5pt,weight:"bold")[参考文献：]]
    render-bib(s("bibliography"),size:7.5pt,leading:7.5pt)
  }
  if ok(s("other")){s("other")}
}
