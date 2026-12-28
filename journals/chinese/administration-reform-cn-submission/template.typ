#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let unit-records=authors.map(a=>a.affiliation_list).flatten()
  let units=unit-records.map(u=>u.name).filter(has).dedup()
  let names(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}).join(if en {", "}else{[　]})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:30mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  let circle(n)=if n<=50 {numbering("①",calc.max(1,n))}else{[(#n)]}
  set footnote.entry(separator:line(length:35%,stroke:.4pt),clearance:7pt,gap:4pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  let row(c,font:zh-serif,size:12pt,weight:"regular",pos:left,above:0pt,below:7pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,font:zh-strong,size:20pt,pos:center,sticky:true,below:12pt)
  if authors.len()>0 {row(names(),size:13pt,pos:center)}
  if units.len()>0 {row(units.join("；"),size:10.5pt,pos:center)}
  if has(s("abstract")) {row([#text(font:zh-strong)[摘要：]#s("abstract")],font:zh-kai,size:11pt)}
  if meta.keywords_list.len()>0 {row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-kai,size:11pt)}
  if signed {
    if has(m("author_bio")) {row([作者简介：#m("author_bio")],size:10.5pt)}
    if has(m("funding")) {row([基金项目：#m("funding")],size:10.5pt)}
  }
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:7pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has(s("appendix")) {render-appendix(s("appendix"))}
  if signed and has(s("acknowledgements")) {row([致谢：#s("acknowledgements")],size:11pt)}
  if has(s("bibliography")) {
    row([参考文献],font:zh-strong,size:12pt,above:9pt,sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:15pt,weight:"bold",pos:center,above:9pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(names(en:true),font:latin-serif,pos:center,size:11pt,sticky:true)}
    let english=unit-records.map(u=>u.at("name_en",default:"")).filter(has).dedup()
    if english.len()>0 {row(english.join("; "),font:latin-serif,pos:center,size:10.5pt,sticky:true)}
    if has(s("abstract-en")) {row([*Abstract:* #s("abstract-en")],font:latin-serif,size:11pt)}
    if meta.keywords_en_list.len()>0 {row([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  }
}
