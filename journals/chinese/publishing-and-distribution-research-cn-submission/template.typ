#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let get(o,k)=o.at(k,default:none)
 let f(k)=get(meta,k)
 let s(k)=get(slots,k)
 let has(x)=x!=none and x!="" and x!=[]
 let cols=slots.bib_entries
 let fund=if named {f("funding")}else{none}
 let tx(x,z:12pt,face:latin-serif+zh-serif,bold:false)=text(font:face,size:z,weight:if bold {"bold"}else{"regular"},top-edge:z,bottom-edge:0pt,x)
 let line-item(k,x,face:latin-serif+zh-serif)=if has(x){
  set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  par(tx([#if has(k) {strong(k);h(.3em)}#x],z:10.5pt,face:face))
 }
 let sect(k)=block(sticky:true,above:9pt,below:5.25pt,tx(k,bold:true,face:zh-sans))
 let units(a)=a.at("affiliation_list",default:()).map(u=>get(u,"name")).filter(has).dedup()
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:latin-serif+zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:24pt,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
 set footnote(numbering:i=>numbering("①",calc.max(1,i - if has(fund) {1}else{0})))
 set footnote.entry(separator:line(length:26%,stroke:.4pt),gap:4pt,clearance:7pt,indent:0pt)
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 set heading(numbering:(..level)=>{
  let s=level.pos()
  numbering(if s.len()==1 {"一、"}else if s.len()==2 {"（一）"}else if s.len()==3 {"1."}else{"（1）"},s.last())
 })
 show heading:hd=>context {
  block(sticky:true,above:if hd.level==1 {9pt}else{5.25pt},below:5.25pt,{
   set par(first-line-indent:0pt)
   tx([#if hd.numbering!=none {counter(heading).display(hd.numbering);h(.35em)}#hd.body],z:if hd.level==1 {13.5pt}else{12pt},bold:hd.level<=2,face:if hd.level<=2 {zh-sans}else{zh-serif})
  })
 }
 show raw:set text(font:mono-stack,size:.9em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false)
 show raw.where(block:true):oni-raw-block
 set math.equation(numbering:"(1)")
 set table(align:center,stroke:none,inset:(x:4pt,y:3pt))
 show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show table:t=>{
  if t.children.any(x=>x.func() in (table.hline,table.vline)){t}
  else {table(columns:t.columns,table.hline(y:0,stroke:.75pt),table.hline(y:1,stroke:.45pt),..t.children,table.hline(stroke:.75pt))}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 {
  set par(first-line-indent:0pt)
  block(width:100%,below:10pt,align(center,tx([#meta.title#if has(fund){footnote(numbering:"*",[基金项目：#fund])}],z:18pt,face:zh-sans,bold:true)))
 }
 line-item("摘要：",s("abstract"))
 if meta.keywords_list.len()>0 {line-item("关键词：",meta.keywords_list.join("；"))}
 if has(f("title_en")) {line-item(none,tx(f("title_en"),z:14pt,face:latin-serif,bold:true),face:latin-serif)}
 line-item("Abstract:",s("abstract-en"),face:latin-serif)
 if meta.keywords_en_list.len()>0 {line-item("Keywords:",meta.keywords_en_list.join("; "),face:latin-serif)}
 v(8pt)
 slots.body
 if has(s("appendix")) {{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
 if named and has(s("acknowledgements")) {line-item("致谢：",s("acknowledgements"))}
 if slots.at("bibliography",default:none) not in (none,[],[ ]) {
  sect([参考文献])
  set text(font:latin-serif+zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  {render-bib(slots.at("bib_manual", default: none),leading:5.25pt,entry-spacing:5.25pt,hanging-indent:17pt);if cols.len()>0{oni-bib-default(mode:"hanging",entries:cols,leading:5.25pt,entry-spacing:5.25pt,hanging-indent:17pt)}}
 }
 if named and authors.len()>0 {
  sect([作者信息])
  for a in authors {
   let org=units(a)
   let em=get(a,"email")
   let phone=get(a,"phone")
   line-item(none,[#strong(a.name)#if org.len()>0 {[　#org.join("；")]}#if has(phone) {[　#phone]}#if has(em) {[　#em]}])
  }
  line-item("联系信息：",f("author_contact"))
 }
}
