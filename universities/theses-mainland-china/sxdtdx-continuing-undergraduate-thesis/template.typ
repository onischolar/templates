#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name)}else {()}
  let get(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let priv(k)={
    let s=meta.at(k,default:none)
    if named and s!=none {str(s)}else {""}
  }
  let br()=pagebreak(weak:true)
  let z=latin-serif+zh-serif
  let hfont=zh-strong
  let dim=(top:25mm,bottom:25mm,left:30mm,right:25mm)
  let f=<sxdtdx-first>
  let ct(t,size:16pt,font:hfont,bold:true)=align(center,text(font:font,size:size,top-edge:size,weight:if bold {"bold"}else {"regular"},t))
  set document(title:meta.title,author:authors)
  set text(font:z,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
  set par(leading:10pt,spacing:10pt,first-line-indent:(amount:24pt,all:true),justify:true)
  set page(paper:"a4",margin:dim,header:none,footer:none)
  if named {
    set page(margin:(top:85pt,bottom:39pt,left:60.05pt,right:48pt))
    set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
    image("sxdtdx-wordmark.png",alt:"山西大同大学校徽及中英文校名",width:190.9pt)
    v(61pt)
    block(inset:(left:78.05pt),text(font:zh-sans,size:42pt,top-edge:42pt,[高等学历继续教育]))
    v(38pt)
    block(inset:(left:25.55pt),text(font:zh-sans,size:42pt,top-edge:42pt,[本科毕业论文]))
    v(36pt)
    let vals=(
      ([题　　目：],meta.title),([姓　　名：],authors.join("、")),([学　　号：],priv("student_id")),([年　　级：],priv("cohort")),
      ([专　　业：],priv("major")),([教 学 点：],priv("teaching_site")),([指导教师：],priv("supervisor")),([职　　称：],priv("supervisor_rank")),([完成日期：],priv("completion_date")),
    )
    let width=445pt
    let rows(gap)=block(inset:(left:49.35pt),width:width,grid(columns:(96pt,1fr),row-gutter:gap,align:(left,center),
      ..vals.map(x=>(text(font:zh-sans,size:18pt,top-edge:18pt,x.first()),
        block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2.5pt),align(center,text(font:z,size:16pt,top-edge:16pt,x.last()))))).flatten()))
    context {
      let h0=measure(rows(22pt)).height
      let usable=397pt
      let gap=calc.max(8pt,22pt - calc.max(0pt,h0 - usable)/8)
      rows(gap)
    }
  }
  set page(footer-descent:38%,footer:context{
    let n=here().page() - query(f).first().location().page() + 1
    if n>0 {align(center,text(font:latin-serif,size:10.5pt,numbering("1",n)))}
  })
  let ab=get("abstract")
  let en=get("abstract-en")
  let abstract(t,a,k,en:false)={
    v(14pt)
    ct(t,font:if en {latin-serif}else {hfont})
    v(if en {12pt}else {14pt})
    let prefix=text(font:if en {latin-serif}else {hfont},weight:"bold",if en {[Abstract: ]}else {[摘　要：]})
    let kp=text(font:if en {latin-serif}else {hfont},weight:"bold",if en {[Key words : ]}else {[关键词：]})
    {
      set text(font:latin-serif,lang:"en") if en
      prefix+a
      let kk=meta.at(k,default:none)
      if has(kk) {par(kp+text(kk.replace(regex("[,;，；] *"),if en {"; "}else {"；"})))}
    }
  }
  if has(ab) {abstract(meta.title,ab,"keywords")}else if not has(en) {[#metadata(none)#f];ct(meta.title);v(20pt)}
  if has(en) {
    block(width:100%,breakable:false,above:0pt,below:0pt,{
      v(22pt)
      abstract(meta.at("title_en",default:[]),en,"keywords_en",en:true)
    })
  }
  set heading(numbering:(..n)=>n.pos().map(str).join("."))
  let b=get("body")
  if has(b) and (has(ab) or has(en)) {
    context if query(heading.where(outlined:true)).any(x=>x.depth<=3) {
      br()
      v(14pt,weak:false)
      ct([目　　录])
      v(44pt)
      set par(first-line-indent:0pt,leading:10pt,spacing:10pt,justify:false)
      set text(font:z,size:12pt,top-edge:12pt,weight:"bold")
      show outline.entry:it=>context{
        let e=it.element
        let l=e.location()
        let n=if e.numbering==none {[]}else {[#numbering(e.numbering,..counter(heading).at(l))#if e.depth==1 {[.]};#h(6pt)]}
        let pg=l.page() - query(f).first().location().page() + 1
        block(width:100%,above:0pt,below:10pt,link(l,[
          #h((e.depth - 1)*24pt)#n#e.body#box(width:1fr,repeat([.],gap:.5pt))#[(#pg)]
        ]))
      }
      outline(title:none,depth:3)
    }
    br()
  }
  if has(ab) or has(en) {[#metadata(none)#f]}
  show footnote.entry:set text(font:z,size:10.5pt,top-edge:10.5pt)
  show footnote.entry:set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
  set footnote.entry(separator:line(length:85pt,stroke:.5pt))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set text(font:z,size:10.5pt,top-edge:10.5pt)
  show figure.where(kind:image):it=>block(it)
  set math.equation(numbering:"(1)")
  if has(b) {
    show heading:it=>context{
      let d=it.depth
      let n=numbering(it.numbering,..counter(heading).at(it.location()))
      block(width:100%,sticky:true,above:if d==1 {10pt}else{0pt},below:10pt,{
        set par(first-line-indent:0pt,justify:false)
        text(font:if d<=2 {hfont}else {z},size:12pt,top-edge:12pt,weight:"bold",[#n#h(6pt)#it.body])
      })
    }
    b
  }
  let section(t)={
    br()
    v(14pt,weak:false)
    show heading: it=>block(width:100%,above:0pt,below:10pt,sticky:true,text(font:z,size:12pt,top-edge:12pt,weight:"bold",it.body))
    heading(level:1,numbering:none,t)
  }
  let bib=slots.at("bib_entries",default:())
  if bib.len()>0 or slots.at("bibliography",default:none) not in (none,[]) {
    section([参考文献])
    set text(font:z,size:10.5pt,top-edge:10.5pt)
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
    slots.at("bib_manual", default: none)
    oni-bib-default(mode:"hanging",entries:bib,hanging-indent:21pt)
  }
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
  if has(get("appendix")) {pagebreak(weak:true);render-appendix(get("appendix"))}
  if named and has(get("acknowledgements")) {
    section([致　　谢])
    get("acknowledgements")
  }
}
