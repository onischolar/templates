#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:))={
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
  set footnote(numbering: page-footnotes("①"))
  let has(x)=x not in (none,"",[],[ ])
  let item(k)=meta.at(k,default:"")
  let section(k)=slots.at(k,default:none)
  let people=if meta.is_blind{()}else{meta.authors}
  let all=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let orgs=all.map(o=>o.name).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let line-part(c,font:zh-serif,fs:11pt,weight:"regular",pos:left,gap:5pt,keep:false)=block(width:100%,below:gap,sticky:keep,{
    set text(font:font,size:fs,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
    align(pos,c)
  })
  let name-list(en:false)=people.map(p=>{
    let translated=p.at("name_en",default:"")
    if en and has(translated){translated}else{p.name}
    let ids=p.at("affiliation_list",default:()).map(a=>a.name).filter(x=>x in orgs).dedup()
    if orgs.len()>1 and ids.len()>0{super(ids.map(n=>str(orgs.position(x=>x==n)+1)).join(","))}
  }).join(if en{", "}else{"　"})
  let affiliations(en:false)={
    let out=()
    for (i,n) in orgs.enumerate(){
      let o=all.find(a=>a.name==n and has(a.at("name_en",default:"")))
      let value=if en{if o!=none{o.name_en}}else{n}
      if has(value){out.push(if orgs.len()>1{[#(i+1). #value]}else{value})}
    }
    if out.len()>0{[(#out.join(if en{"; "}else{"；"}))]}
  }
  let meta-notes=if meta.is_blind{()}else{
    (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系方式：")).filter(x=>has(item(x.first())))
  }
  let footer-info=block(width:100%,{
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    line(length:30%,stroke:.5pt)
    for (k,label) in meta-notes{[#strong[#label]#item(k)];parbreak()}
  })
  if meta-notes.len()>0{context{if measure(footer-info,width:160mm).height < 52mm{place(bottom,float:true,clearance:7pt,footer-info)}}}
  if has(meta.title){line-part(meta.title,fs:19pt,pos:center,gap:9pt,keep:has(item("subtitle")) or people.len()>0)}
  if has(item("subtitle")){line-part([——#item("subtitle")],fs:14pt,pos:center,keep:people.len()>0)}
  if people.len()>0{
    line-part(name-list(),fs:12pt,pos:center,keep:has(affiliations()))
    if has(affiliations()){line-part(affiliations(),fs:10pt,pos:center,gap:8pt)}
  }
  if has(section("abstract")){line-part([#strong[摘　要：]#section("abstract")],fs:10.5pt)}
  if meta.keywords_list.len()>0{line-part([#strong[关键词：]#meta.keywords_list.join("；")],fs:10.5pt)}
  let labels=()
  for (k,l) in (("clc","中图分类号："),("document_code","文献标识码：")){
    if has(item(k)){labels.push([#strong[#l]#item(k)])}
  }
  if labels.len()>0{line-part(labels.join(h(1.5em)),fs:9.5pt,gap:8pt)}
  if meta-notes.len()>0{context{if measure(footer-info,width:160mm).height >=52mm{footer-info}}}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{numbering("1.",n.last())}
    else if n.len()==4{[（#n.last()）]}
    else{numbering("①",n.last())}
  })
  show heading:set text(font:zh-serif,size:12pt,weight:"regular")
  show heading.where(level:1):set text(size:14pt)
  show heading:set align(left)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:4pt,align(left,text(size:9.5pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if has(section("body")){section("body")}
  if has(section("appendix")){render-appendix(section("appendix"))}
  if not meta.is_blind and has(section("acknowledgements")){heading(numbering:none)[致谢];section("acknowledgements")}
  // Ordinary citations and notes are page notes; ancient-text parenthetical citations stay in body.
  if has(section("bib_manual")){heading(numbering:none)[补充文献];section("bib_manual")}
  if has(item("title_en")) or has(section("abstract-en")) or meta.keywords_en_list.len()>0{
    if has(item("title_en")){line-part(item("title_en"),font:latin-serif,fs:15pt,weight:"bold",pos:center,keep:people.len()>0)}
    if people.len()>0{
      line-part(name-list(en:true),font:latin-serif,fs:11pt,pos:center,keep:has(affiliations(en:true)))
      if has(affiliations(en:true)){line-part(affiliations(en:true),font:latin-serif,fs:10pt,pos:center)}
    }
    if has(section("abstract-en")){line-part([#strong[Abstract: ]#section("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{line-part([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
