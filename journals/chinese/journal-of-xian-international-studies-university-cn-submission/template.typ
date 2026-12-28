#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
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
  let has(v)=v not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let people=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:people.map(a=>a.name))
  // The manuscript is single-column; the printed journal uses two columns.
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.75pt,spacing:5.75pt,justify:true)
  let title-line(body,en:false,size:16pt)=block(width:100%,above:0pt,below:9pt,sticky:true,{
    set text(font:if en{latin-serif}else{zh-strong},size:size,weight:"bold")
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    align(center,body)
  })
  let summary(label,body,en:false)=block(width:100%,above:0pt,below:5.5pt,{
    set text(font:if en{latin-serif}else{zh-serif},size:9.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
    text(font:if en{latin-serif}else{zh-strong},weight:"bold",label)
    body
  })
  title-line(meta.title)
  if has(part("abstract")){summary("摘　要：",part("abstract"))}
  if meta.keywords_list.len()>0{summary("关键词：",meta.keywords_list.join("；"))}
  let codes=()
  for (key,label) in (("clc","中图分类号："),("document_code","文献标识码：")){
    if has(val(key)){codes.push([#label#val(key)])}
  }
  if codes.len()>0{summary("",codes.join(h(1.5em)))}
  if has(val("title_en")){title-line(val("title_en"),en:true,size:13pt)}
  if has(part("abstract-en")){summary("Abstract: ",part("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0{summary("Key words: ",meta.keywords_en_list.join("; "),en:true)}
  let headnum(..args)={
    let ns=args.pos()
    if ns.len()==1{str(ns.first())+ "."}else{ns.map(str).join(".")}
  }
  set heading(numbering:headnum)
  show heading: set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-kai,weight:"regular")
  show heading: set par(first-line-indent:0pt,justify:false,leading:5.75pt,spacing:5.75pt)
  show heading: set block(above:6pt,below:5.75pt,sticky:true)
  set figure(numbering:"1")
  show figure: set block(above:5.75pt,below:5.75pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:zh-serif,size:9.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show figure.caption:set align(center)
  show table.cell:set text(size:9.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set table(stroke:.35pt)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  if has(part("body")){part("body")}
  if has(part("appendix")){render-appendix(part("appendix"))}
  let entries=slots.at("bib_entries",default:())
  let manual=part("bib_manual")
  if has(manual) or entries.len()>0 or has(part("bibliography")){
    heading(numbering:none)[参考文献]
    set text(font:zh-serif,size:7.5pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    if entries.len()>0{
      if has(manual){render-bib(manual,size:7.5pt,leading:4.5pt,entry-spacing:4.5pt)}
      if slots.at("bib_entries",default:()).any(e=>e.label!=none){
        oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:4.5pt,entry-spacing:4.5pt)
      }else{
        // Use the engine's author-surname rank within the two required groups.
        let arranged=entries.sorted(key:e=>(if e.at("lang",default:"")=="zh"{1}else{0},e.order))
        let numbered=()
        for (i,e) in arranged.enumerate(){
          numbered.push(e+(label:[\[#(i+1)\]]))
        }
        oni-bib-default(mode:"grid",entries:numbered,leading:4.5pt,entry-spacing:4.5pt)
      }
    }else if has(manual){render-bib(manual,size:7.5pt,leading:4.5pt,entry-spacing:4.5pt)}
    else{render-bib(part("bibliography"),size:7.5pt,leading:4.5pt,entry-spacing:4.5pt)}
  }
  // Identifying information belongs to a separate submission page, not the reviewed manuscript.
  let info=()
  for a in people{
    let name=a.name
    let english=a.at("name_en",default:"")
    let units=a.at("affiliation_list",default:())
    let orgs=units.map(u=>if has(u.at("name_en",default:"")){[#u.name / #u.name_en]}else{u.name})
    info.push([#name#if has(english){[（#english）]}#if a.at("corresponding",default:false){[（通信作者）]}#if orgs.len()>0{[：#orgs.join("；")]}])
  }
  for (key,label) in (("author_bio","作者简介"),("funding","基金项目"),("corresponding_info","通信作者"),("contact_address","联系方式")){
    if has(val(key)){info.push([#label：#val(key)])}
  }
  if not meta.is_blind and (info.len()>0 or has(part("acknowledgements"))){
    pagebreak(weak:true)
    title-line([作者信息],size:14pt)
    block(width:100%,{
      set par(first-line-indent:0pt,leading:5.75pt,spacing:5.75pt,justify:false)
      text(font:zh-strong,weight:"bold")[题名：]
      meta.title
      parbreak()
      if has(val("title_en")){text(font:latin-serif,weight:"bold")[Title: ];val("title_en");parbreak()}
      for item in info{item;parbreak()}
      if has(part("acknowledgements")){text(font:zh-strong,weight:"bold")[致谢：];part("acknowledgements")}
    })
  }
}
