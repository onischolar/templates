#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      set block(above: step, below: step);it
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 show: oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let ok(x)=x!=none and x!="" and x!=[]
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let us(a)=a.affiliation_list.map(x=>x.name).filter(ok).dedup()
 let units=a.map(us).flatten().dedup()
 let refnum(v)=units.position(u=>u==v)+1
 let centerline(t,sz,face,above:0pt,below:0pt,bold:false)={
  set par(first-line-indent:0pt,leading:5.4pt,spacing:5.4pt,justify:false)
  block(width:100%,sticky:true,above:above,below:below,align(center,text(font:face,size:sz,top-edge:sz,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},t)))
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(paper:"a4",margin:(x:88pt,y:74pt),header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.3pt,top-edge:10.3pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:20.6pt,all:true),leading:5.4pt,spacing:5.4pt,justify:true)
 let lab(x)=text(font:zh-sans,weight:"bold",x)
 set footnote.entry(separator:[],clearance:0pt,gap:0pt,indent:0pt)
 show footnote.entry:e=>if e.note.numbering=="*"{
  set text(font:zh-serif,size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  block(width:100%,above:8pt,{line(length:26%,stroke:.42pt);v(4pt);par([#"*"#h(.6em)#e.note.body])})
 }
 set heading(numbering:(..a)=>numbering(("一、","（一）","1.","（1）").at(calc.min(a.pos().len()-1,3)),a.pos().last()))
 show heading:h=>block(width:100%,sticky:true,above:8pt,below:5.4pt,{
  set par(first-line-indent:0pt,justify:false)
  set align(if h.level==1{center}else{left})
  text(font:if h.level==1{zh-sans}else{zh-serif},size:10.3pt,weight:if h.level==1{"bold"}else{"regular"},h)
 })
 show quote.where(block:true):q=>{
  set par(first-line-indent:(amount:20.6pt,all:true))
  block(width:100%,inset:(left:20.6pt),above:5.4pt,below:5.4pt,par(q.body))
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
  (if ok(fund){([#lab([基金项目：])#fund],)}else{()} )+(if ok(s("acknowledgements")){(s("acknowledgements"),)}else{()})
 }
 v(109pt)
 centerline([#meta.title#if tn.len()>0{footnote(numbering:"*",tn.join(linebreak()))}],20pt,zh-serif,below:24pt,bold:true)
 if ok(m("subtitle")){
  block(width:100%,sticky:true,below:22pt,align(right,text(font:zh-kai,size:13pt,top-edge:13pt,bottom-edge:0pt,[——#m("subtitle")])))
 }
 if a.len()>0{
  centerline(a.map(x=>[#x.name#if units.len()>1 and us(x).len()>0{super(us(x).map(y=>str(refnum(y))).join(","))}]).join("　"),13pt,zh-kai,below:20pt)
 }
 if units.len()>0{
  let lines=units.map(x=>[#if units.len()>1{super(str(refnum(x)));h(.3em)}#x])
  centerline([（#lines.join("；")）],10pt,zh-serif,below:14pt)
 }
 if ok(s("abstract")) or meta.keywords_list.len()>0{
  block(width:100%,above:4pt,below:4pt,{
   set text(font:zh-serif,size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
   set par(first-line-indent:(amount:17pt,all:true),leading:5.5pt,spacing:5.5pt)
   if ok(s("abstract")){par([#lab([\[摘#h(.85em)要\]])#h(.3em)#s("abstract")])}
   if meta.keywords_list.len()>0{par([#lab([\[关键词\]])#h(.3em)#meta.keywords_list.join("；")])}
  })
 }
 let cs=(("中图分类号",m("clc")),("文献标识码",m("doc_code")),("文章编号",m("article_code"))).filter(x=>ok(x.last()))
 if cs.len()>0{
  set text(size:8.5pt)
  set par(first-line-indent:17pt)
  par(cs.map(x=>[#lab([\[#x.first()\]])#h(.4em)#x.last()]).join(h(1.2em)))
 }
 v(10pt)
 let end-c=counter("gy-end")
 {
  show footnote:v=>{
   end-c.step()
   context [#metadata((end-c.get().first(),v.body)) <gy-endnote>#super(numbering("①",end-c.get().first()))]
  }
  slots.body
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
  if ok(s("appendix")){render-appendix(s("appendix"), bare:{centerline([附录],10.3pt,zh-sans,above:9pt,below:5.4pt,bold:true)})}
 }
 let heading-end(x,sz:8.5pt)=block(width:100%,sticky:true,above:10pt,below:4pt,{
  set par(first-line-indent:0pt)
  text(font:zh-sans,size:sz,weight:"bold",x)
 })
 context {
  let notes=query(<gy-endnote>)
  if notes.len()>0{
   heading-end([附注：],sz:10pt)
   set text(font:zh-serif,size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,hanging-indent:17pt,leading:5.5pt,spacing:5.5pt)
   for nt in notes{
    let (j,b)=nt.value
    par([#numbering("①",j)#h(.4em)#b])
   }
  }
 }
 if slots.at("bibliography",default:none) not in (none,[]){
  heading-end([参考文献：])
  {
   set text(font:zh-serif,size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
   { {set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,hanging-indent:17pt);(slots.at("bib_manual", default: none))};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries.map(e=>e+(label:none,)),hanging-indent:17pt,leading:5.5pt,entry-spacing:5.5pt)}}
  }
 }
 let en={
  if ok(m("title_en")){centerline(m("title_en"),14pt,latin-serif,below:5pt,bold:true)}
  set text(font:latin-serif,lang:"en",size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  if ok(s("abstract-en")){par([#strong[Abstract:] #s("abstract-en")])}
  if meta.keywords_en_list.len()>0{par([#strong[Keywords:] #meta.keywords_en_list.join("; ")])}
  {
  if not meta.is_blind and ok(m("bio")){
  set text(size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  par([#lab([【作者简介】])#m("bio")])
 }
  }
 }
 if ok(en){context block(width:100%,above:12pt,breakable:measure(block(width:419pt,en)).height>648pt,en)}
}
