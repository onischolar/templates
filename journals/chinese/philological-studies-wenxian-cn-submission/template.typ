#import "/__oni__/prelude.typ": *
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
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
 show:oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let p(v)=v!=none and v!="" and v!=[]
 let z=10.5pt
 let g=7.6pt
 let main-font=(..latin-serif,..zh-serif)
 let number-head=("一、","（一）","1.","（1）")
 let mode=f("documents")
 let authorsheet=mode!="article" and (mode=="author" or a.len()>0 or p(f("details")))
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(width:485pt,height:726pt,margin:(x:65pt,top:70pt,bottom:60pt),header:counter(footnote).update(0),footer:none,numbering:none)
 set text(font:main-font,size:z,top-edge:z,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:g,spacing:g,justify:true)
 let title(t,x,font,above:0pt,below:0pt,weight:"regular")=block(width:100%,above:above,below:below,sticky:true,{
  set par(first-line-indent:0pt,leading:g,spacing:g,justify:false)
  align(center,text(font:font,size:x,top-edge:x,bottom-edge:0pt,weight:weight,t))
 })
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:29%,stroke:.42pt),clearance:10pt,gap:6.4pt,indent:0pt)
 show footnote.entry:set text(font:main-font,size:9.1pt,top-edge:9.1pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:6.4pt,spacing:6.4pt)
 let tars=slots.bib_entries.map(x=>x.target).filter(p).map(label)
 show link:x=>if not other-style and (x.dest in tars) {x.body}else{x}
 set heading(numbering:(..r)=>numbering(number-head.at(calc.min(r.pos().len()-1,3)),r.pos().last()))
 show heading:x=>context{
  let h=if x.level <= 2 and x.numbering!=none{counter(heading).display(x.numbering)+x.body}else{x.body}
  if x.level==1{title(h,12pt,zh-sans,above:8pt,below:8pt,weight:"bold")}
  else{
   block(width:100%,above:6pt,below:6pt,sticky:true,{
    set par(first-line-indent:(amount:2em,all:true),justify:false)
    pad(left:21pt,text(font:zh-serif,h))
   })
  }
 }
 show quote.where(block:true):q=>block(width:100%,above:g,below:g,{
  set par(first-line-indent:0pt,leading:g,spacing:g,justify:true)
  pad(left:21pt,text(font:zh-fangsong,size:z,top-edge:z,bottom-edge:0pt,q.body))
 })
 set math.equation(numbering:"(1)")
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(.7em)])
 show figure.caption:set align(center)
 show figure.caption:set text(size:9.1pt,top-edge:9.1pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show figure.caption.where(position:top):set block(sticky:true)
 set table(align:center,stroke:.4pt,inset:(x:3pt,y:2.5pt))
 show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 if mode!="author"{
  v(61pt)
  title([#meta.title#if not meta.is_blind and p(f("funding")){footnote(numbering:_=>text("*"),[课题来源：#f("funding")])}],15pt,zh-serif,below:17pt)
  if not meta.is_blind and p(f("funding")){counter(footnote).update(0)}
  if p(f("subtitle")){title(f("subtitle"),12pt,zh-serif,below:12pt)}
  if a.len()>0{title(a.map(x=>x.name).join("　"),12pt,zh-serif,below:12pt)}
  if p(s("abstract")){
   set text(font:zh-fangsong)
   par([#text(font:zh-sans,weight:"bold",[内容摘要：])#s("abstract")])
  }
  if meta.keywords_list.len()>0{par([#text(font:zh-sans,weight:"bold",[关键词：])#meta.keywords_list.join("　")])}
  v(13pt)
  s("body")
  if p(s("appendix")){render-appendix(s("appendix"))}
  if other-style and slots.at("bibliography", default: none) not in (none, [], [ ]) {
    parbreak()
    slots.at("bibliography", default: none)
  } else if not other-style and slots.at("bib_manual", default: none) not in (none, [], [ ]) {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
 }
 if authorsheet{
  if mode!="author"{pagebreak(weak:true)}
  title([作者介绍],15pt,zh-serif,below:18pt)
  title(meta.title,12pt,zh-serif,below:12pt)
  for au in a{
   let units=au.affiliation_list.map(y=>y.name).filter(p).dedup()
   par([#strong(au.name)#if units.len()>0{[　#units.join("；")]}])
  }
  if not meta.is_blind and p(f("details")){for ln in f("details").split("\n"){if p(ln){par(text(ln))}}}
 }
}
