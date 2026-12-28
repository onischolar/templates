#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let ok(x)=x!=none and x!="" and x!=[]
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let us(a)=a.affiliation_list.map(x=>x.name).filter(ok).dedup()
 let units=a.map(us).flatten().dedup()
 let refnum(v)=units.position(u=>u==v)+1
 let centerline(t,sz,face,above:0pt,below:0pt,bold:false)={
  set par(first-line-indent:0pt,leading:6.43pt,spacing:6.43pt,justify:false)
  block(width:100%,sticky:true,above:above,below:below,align(center,text(font:face,size:sz,top-edge:sz,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},t)))
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(width:210mm,height:285mm,margin:(left:66.7pt,right:65pt,top:74pt,bottom:55pt),header:none,footer:none,numbering:none,columns:2)
 set columns(gutter:18pt)
 set text(font:zh-serif,size:10.77pt,top-edge:10.77pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:23pt,all:true),leading:6.43pt,spacing:6.43pt,justify:true)
 let lab(x)=text(font:zh-sans,weight:"bold",x)
 set footnote.entry(separator:[],clearance:0pt,gap:0pt,indent:0pt)
 show footnote.entry:e=>if e.note.numbering=="*"{
  set text(font:zh-serif,size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  block(width:100%,above:8pt,{line(length:26%,stroke:.42pt);v(4pt);par([#"*"#h(.6em)#e.note.body])})
 }
 set heading(numbering:(..a)=>numbering(("一、","（一）","1.","（1）").at(calc.min(a.pos().len()-1,3)),a.pos().last()))
 show heading:h=>block(width:100%,sticky:true,above:8pt,below:6.43pt,{
  set par(first-line-indent:0pt,justify:false)
  set align(if h.level==1{center}else{left})
  text(font:if h.level==1{zh-sans}else{zh-serif},size:10.77pt,weight:if h.level==1{"bold"}else{"regular"},h)
 })
 show quote.where(block:true):q=>{
  set par(first-line-indent:(amount:23pt,all:true))
  block(width:100%,inset:(left:23pt),above:6.43pt,below:6.43pt,par(q.body))
 }
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(.6em)])
 show figure.caption:set align(center)
 show figure.caption:set text(font:zh-serif,size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
 set table(stroke:none,inset:(x:3pt,y:3pt))
 show table.cell:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.55pt),..hd.children,table.hline(stroke:.35pt)),..t.children.slice(1),table.hline(stroke:.55pt))
  }else{t}
 }
 let tn=if meta.is_blind{()}else{
  let fund=m("funding")
  (if ok(fund){([#lab([基金项目：])#fund],)}else{()} )
 }
 let front = {
 v(64pt)
 centerline([#meta.title#if tn.len()>0{super("*")}],19.7pt,zh-sans,below:24pt,bold:true)
 if ok(m("subtitle")){
  block(width:100%,sticky:true,below:22pt,align(right,text(font:zh-kai,size:13pt,top-edge:13pt,bottom-edge:0pt,[——#m("subtitle")])))
 }
 if a.len()>0{
  centerline(a.map(x=>[#x.name#if units.len()>1 and us(x).len()>0{super(us(x).map(y=>str(refnum(y))).join(","))}]).join("　"),13.68pt,zh-kai,below:21pt)
 }
 if units.len()>0{
  let lines=units.map(x=>[#if units.len()>1{super(str(refnum(x)));h(.3em)}#x])
  centerline([（#lines.join("；")）],10pt,zh-serif,below:14pt)
 }
 if ok(s("abstract")) or meta.keywords_list.len()>0{
  block(width:100%,above:5pt,below:6pt,{
   set text(font:zh-kai,size:10.29pt,top-edge:10.29pt,bottom-edge:0pt)
   set par(first-line-indent:(amount:19.5pt,all:true),leading:6.11pt,spacing:6.11pt)
   if ok(s("abstract")){par([#lab([［摘#h(.8em)要］])#h(.45em)#s("abstract")])}
   if meta.keywords_list.len()>0{par([#lab([［关键词］])#h(.45em)#meta.keywords_list.join("；")])}
  })
 }
 v(12pt)
 }
 place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,front))
 if tn.len()>0{place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,{
  set text(font:zh-serif,size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  line(length:26%,stroke:.42pt);v(4pt);par([#"*"#h(.6em)#tn.join(linebreak())])
 }))}

 set footnote(numbering:"①")
 show figure.where(scope:"parent"): f=>{
  show footnote:v=>[#metadata(v.location()) <yjsy-float-note>#v]
  f
 }
 let end-c=counter("yjsy-end")
 {
  show footnote:v=>{
   end-c.step()
   context [#metadata((end-c.get().first(),v.body,v.location())) <yjsy-endnote>#super(numbering("①",end-c.get().first()))]
  }
  slots.body
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if ok(s("appendix")){
    render-appendix(s("appendix"),heading-style:v=>centerline(v,10.77pt,zh-sans,above:9pt,below:6.43pt,bold:true))
  }
 }
 let heading-end(x,sz:8.5pt)=block(width:100%,sticky:true,above:10pt,below:4pt,{
  set par(first-line-indent:0pt)
  text(font:zh-sans,size:sz,weight:"bold",x)
 })
 context {
  let floats=query(<yjsy-float-note>).map(x=>x.value)
  let notes=query(<yjsy-endnote>).filter(x=>x.value.at(2) not in floats)
  if notes.len()>0{
   heading-end([注释：],sz:10pt)
   set text(font:zh-serif,size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,hanging-indent:17pt,leading:5.5pt,spacing:5.5pt)
   for nt in notes{
    let (j,b,_)=nt.value
    par([#numbering("①",j)#h(.4em)#b])
   }
  }
 }
 if (slots.at("bibliography",default:none) not in (none,[],[ ])){
  heading-end([参考文献：])
  {
   set text(font:zh-serif,size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
   manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries,hanging-indent:13pt,leading:5.5pt,entry-spacing:5.5pt)
  }
 }
 let tail = {
 if not meta.is_blind{
  set text(font:zh-kai,size:10.29pt,top-edge:10.29pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:19.5pt,all:true),leading:6.11pt,spacing:6.11pt)
  if ok(m("bio")){par([#lab([［作者简介］])#h(.45em)#m("bio")])}
  if ok(s("acknowledgements")){par([#lab([致谢：])#s("acknowledgements")])}
 }
 let enunits(u)={
  let e=a.map(x=>x.affiliation_list).flatten().find(x=>x.name==u and ok(x.at("name_en",default:none)))
  if e!=none{e.name_en}
 }
 let ea=a.filter(x=>ok(x.at("name_en",default:none)))
 let en={
  if ok(m("title_en")){centerline(m("title_en"),11.74pt,latin-serif,below:8pt,bold:true)}
  if ea.len()>0{
   centerline(ea.map(x=>[#x.name_en#if units.len()>1{let ux=us(x).filter(u=>enunits(u)!=none);if ux.len()>0{super(ux.map(y=>str(refnum(y))).join(","))}}]).join(", "),10.29pt,latin-serif,below:8pt)
   let active=ea.map(us).flatten().dedup()
   let eu=units.filter(u=>u in active and enunits(u)!=none).map(u=>[#if units.len()>1{str(refnum(u))+". "}#enunits(u)])
   if eu.len()>0{centerline([(#eu.join("; "))],9pt,latin-serif,below:7pt)}
  }
  set text(font:latin-serif,lang:"en",size:10.29pt,top-edge:10.29pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6.43pt,spacing:6.43pt)
  pad(left:20pt,right:20pt,{
   if ok(s("abstract-en")){par([#strong[Abstract:] #s("abstract-en")])}
   if meta.keywords_en_list.len()>0{par([#strong[Key words:] #meta.keywords_en_list.join("; ")])}
  })
 }
 if ok(en){block(width:100%,above:17pt,en)}
 }
 if tail not in (none,[],[ ]) {place(bottom,scope:"parent",float:true,clearance:12pt,block(width:100%,tail))}
}
