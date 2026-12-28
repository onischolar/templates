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
  let other-style = meta.at("style", default: none) not in (none, "", "chicago-notes-bibliography")
 show: oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let ok(x)=x!=none and x!="" and x!=[]
 let e=a.filter(x=>ok(x.at("name_en",default:none)))
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let units(p,en:false)=p.map(x=>x.affiliation_list).flatten().map(x=>x.at(if en{"name_en"}else{"name"},default:none)).filter(ok).dedup()
 let align-line(v,pt,face,above:0pt,below:0pt,lead:6.5pt,weight:"regular",slanted:false)={
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
  block(width:100%,sticky:true,above:above,below:below,
   align(center,text(font:face,size:pt,top-edge:pt,bottom-edge:0pt,weight:weight,style:if slanted{"italic"}else{"normal"},v)))
 }
 let splice(u,en:false)=if u.len()>0{
  if en{[(#u.join("; "))]}else{[(#u.join("；"))]}
 }
 let targets=slots.bib_entries.map(x=>x.target).filter(ok).map(label)
 let field(k,v)=if ok(v){par([#k#v])}
 let intro(v)=v in ([引言],[引　言],[引 言])
 let first=slots.body.fields().at("children",default:()).find(x=>x.func()==heading)
 let off=if first!=none and intro(first.body){1}else{0}
 set page(width:629.18pt,height:841.79pt,margin:(x:87.9pt,top:114.5pt,bottom:79.1pt),
   header:counter(footnote).update(0),footer:none,numbering:none)
 set document(title:meta.title,author:a.map(x=>x.name))
 set text(font:(latin-serif,zh-serif).flatten(),lang:"zh",size:10.8pt,top-edge:10.8pt,bottom-edge:0pt)
 set par(leading:6.38pt,spacing:6.38pt,justify:true,first-line-indent:(amount:21.9pt,all:true))
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:25%,stroke:.4pt),clearance:7pt,gap:5.7pt,indent:14.6pt)
 show footnote.entry:set par(leading:5.7pt,spacing:5.7pt,first-line-indent:0pt)
 show footnote.entry:set text(font:(latin-serif,zh-serif).flatten(),size:7.8pt,top-edge:7.8pt,bottom-edge:0pt)
 show link:l=>if not other-style and (l.dest in targets) {l.body}else{l}
 set heading(numbering:(..seq)=>{
  let p=seq.pos()
  let n=if p.len()==1{p.first()-off}else{p.last()}
  if n < 1{[]}else{numbering(("一、","(一)","1.","(1)").at(calc.min(p.len()-1,3)),n)}
 })
 show heading:hd=>context{
  let n=if hd.numbering!=none{counter(heading).display(hd.numbering)}else{none}
  let content=[#n#if n!=none and hd.level==1{h(.4em)}#hd.body]
  if hd.level==1{
   align-line(content,11.8pt,zh-sans,above:14.3pt,below:14.6pt,weight:"bold")
  }else{
   block(width:100%,sticky:true,above:6.38pt,below:6.38pt,inset:(left:21.9pt),text(font:zh-serif,weight:"bold",content))
  }
 }
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(1em)])
 show figure.caption:set align(center)
 show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
 show figure.caption.where(position:top):c=>block(sticky:true,c)
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:t=>{
  let head=t.children.at(0,default:none)
  if head!=none and head.func()==table.header and not t.children.any(x=>x.func() in (table.hline,table.vline)){
    table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..head.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let note(p)=if p.len()>0{
  let bio=if ok(f("bio")){f("bio")}else{p.map(x=>x.name).join("、")}
  let rows=(("基金项目：",f("funding")),("作者简介：",bio),("联系方式：",f("contact")),("致谢：",s("acknowledgements")))
  text(size:8.8pt,top-edge:8.8pt,bottom-edge:0pt,rows.filter(r=>ok(r.last())).map(r=>[#text(font:zh-sans,r.first())#r.last()]).join(linebreak()))
 }
 v(44.8pt)
 align-line(meta.title,18.7pt,zh-serif)
 if ok(f("subtitle")){align-line(f("subtitle"),13pt,zh-serif,above:12pt)}
 if a.len()>0{
  align-line([#a.map(x=>x.name).join("　")#footnote(numbering:n=>[],note(a))],14pt,zh-kai,above:39.3pt)
  counter(footnote).update(0)
  let u=units(a)
  if u.len()>0{align-line(splice(u),10.3pt,(latin-serif,zh-serif).flatten(),above:18.7pt)}
 }
 if ok(s("abstract")) or meta.keywords_list.len()>0{
  block(width:100%,inset:(x:21.9pt),above:23.5pt,below:23.4pt)[
   #set text(font:zh-kai,size:10.3pt,top-edge:10.3pt,bottom-edge:0pt)
   #set par(leading:6.4pt,spacing:6.4pt,first-line-indent:(amount:21pt,all:true))
   #field(text(font:zh-sans,weight:"bold")[摘#h(1em)要：#h(.7em)],s("abstract"))
   #if meta.keywords_list.len()>0{field(text(font:zh-sans,weight:"bold")[关键词：#h(.7em)],meta.keywords_list.join("；"))}
  ]
 }
 slots.body
 if ok(s("appendix")){render-appendix(s("appendix"))}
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
 {
  set text(font:latin-serif,size:10.3pt,top-edge:10.3pt,bottom-edge:0pt,lang:"en")
  set par(leading:6.4pt,spacing:6.4pt,first-line-indent:0pt)
  if ok(f("title_en")){align-line(f("title_en"),13.7pt,latin-serif,above:24pt,lead:6.5pt,weight:"bold")}
  if e.len()>0{
   align-line(e.map(x=>x.name_en).join(", "),10.3pt,latin-serif,above:27.3pt,weight:"bold")
   let u=units(e,en:true)
   if u.len()>0{align-line(splice(u,en:true),10.3pt,latin-serif,above:14.8pt,slanted:true)}
  }
  if ok(s("abstract-en")){v(20pt);field(strong[Abstract: ],s("abstract-en"))}
  if meta.keywords_en_list.len()>0{field(strong[Key words: ],meta.keywords_en_list.join("; "))}
 }
}
