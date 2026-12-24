#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let name=if blind {()}else {meta.authors.map(x=>x.name)}
  let s(k)=slots.at(k,default:none)
  let v0(k)=meta.at(k,default:none)
  let p(k)=if blind or v0(k)==none {""}else {v0(k)}
  let has(x)=x not in (none,"",[],[ ])
  let br()=pagebreak(weak:true)
  let sg=latin-serif+zh-serif
  let he=zh-strong
  let dim=(top:30mm,bottom:25mm,left:35mm,right:25mm)
  let front-dim=(top:33mm,bottom:20mm,left:25mm,right:25mm)
  let tx(a,x,font:sg,bold:false)=text(font:font,size:a,top-edge:a,bottom-edge:0pt,weight:if bold {"bold"}else {"regular"},x)
  let ct(a,x,font:he,bold:false)=align(center,tx(a,x,font:font,bold:bold))
  let mark-ab=<suse-abstract>
  let mark-en=<suse-abstract-en>
  let mark-main=<suse-main>
  let ref-mark=<suse-references>
  let ack-mark=<suse-acknowledgements>
  let app-mark=<suse-appendix>
  let z=s("abstract")
  let e=s("abstract-en")
  let b=s("body")
  let full=has(z) or has(e)
  set document(title:meta.title,author:name)
  set page(paper:"a4",margin:dim,header:none,footer:none)
  set text(font:sg,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:24pt,all:true),leading:10pt,spacing:10pt,justify:true)
  if not blind {
    set page(margin:(left:30mm,right:20mm,top:33mm,bottom:20mm))
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    v(123.75pt)
    ct(18pt,[四川轻化工大学高等学历继续教育毕业论文（设计）])
    context {
      let tit=ct(22pt,meta.title)
      let ext=calc.max(0pt,measure(block(width:453.5pt,tit)).height - 22pt)
      v(calc.max(45pt,120pt - .65*ext))
      tit
    }
    v(71.6pt)
    let cells=(([学　生：],name.join("、")),([学　号：],p("student_no")),([专　业：],p("major")),([班　级：],p("student_class")),([指导教师：],p("supervisor")))
    align(center,grid(columns:(104pt,225pt),row-gutter:15.2pt,align:left+top,
      ..cells.map(q=>(tx(16pt,q.first(),font:he),tx(16pt,q.last(),font:he))).flatten()))
    v(47.3pt)
    ct(18pt,[四川轻化工大学继续教育学院])
    if has(p("defense_month")) {v(27.9pt);ct(16pt,p("defense_month"))}
    br()
  }
  let pg(at)=context {
    let main=query(mark-main).first().location().page()
    let f=(query(mark-ab)+query(mark-en)).at(0,default:none)
    if at.page()>=main {str(at.page() - main + 1)}
    else if f!=none {numbering("I",at.page() - f.location().page() + 1)}
  }
  let footer=context align(center,tx(9pt,pg(here()),font:latin-serif))
  set page(margin:front-dim,footer-descent:22%,footer:context {footer},header:none)
  let abstract(x,k,h,key,a,english:false)=if has(x) {
    [#metadata(none)#a]
    v(14pt);ct(14pt,h,font:if english {latin-serif}else {he},bold:english);v(11pt)
    {
      set text(font:latin-serif,lang:"en") if english
      x
      let kw=v0(k)
      if has(kw) {v(12pt);par(tx(12pt,key,font:if english {latin-serif}else {he},bold:true)+kw.replace(regex("[,;，；] *"),if english {", "}else {"，"}))}
    }
    br()
  }
  abstract(z,"keywords",[摘　要],[关键词：],mark-ab)
  abstract(e,"keywords_en",[Abstract],[Key words: ],mark-en,english:true)
  let head=block(width:100%,above:0pt,below:0pt,context {
    let marks=((ref-mark,"参考文献"),(ack-mark,"致谢"),(app-mark,"附录"))
    let current=marks.filter(t=>query(t.first()).any(a=>a.location().page()<=here().page()))
    let right=if current.len()==0 {""}else {current.last().last()}
    grid(columns:(1fr,auto),tx(9pt,[四川轻化工大学高等学历继续教育毕业论文（设计）]),tx(9pt,right))
    v(4pt)
    line(length:100%,stroke:.75pt)
  })
  set page(margin:dim,header-ascent:28%,header:head,footer:context {footer},footer-descent:38%)
  let nums(..x)=x.pos().map(str).join(".")
  set heading(numbering:nums)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:it=>{
    let d=it.depth
    let a=if d==1 {14pt}else {12pt}
    block(width:100%,above:if d>=4 {0pt}else {11pt},below:if d==1 {11pt}else {0pt},sticky:true,context {
      let pr=if it.numbering==none {[]}else {[#numbering(it.numbering,..counter(heading).get())#h(.5em)]}
      let row=tx(a,pr+it.body,font:if d<=2 {he}else {sg})
      if d==1 {align(center,row)}else {row}
    })
  }
  if full {
    let row(n,at,l)=block(width:100%,above:0pt,below:6pt,{
      set par(first-line-indent:0pt,justify:false)
      link(at,[#h((l - 1)*12pt)#tx(if l==1 {14pt}else {12pt},n,font:if l<=2 {he}else {sg})#box(width:1fr,repeat([.],gap:.45pt))#tx(12pt,pg(at),font:latin-serif)])
    })
    ct(16pt,[目　录]);v(15pt)
    context {
      if has(z) {row([摘　要],query(mark-ab).first().location(),1)}
      if has(e) {row([Abstract],query(mark-en).first().location(),1)}
      show outline.entry:o=>context {
        let a=o.element;let p=a.location()
        let n=if a.numbering==none {[]}else {[#numbering(a.numbering,..counter(heading).at(p))#h(.5em)]}
        row(n+a.body,p,a.depth)
      }
      outline(title:none,depth:3)
    }
    br()
  }
  [#metadata(none)#mark-main]
  set super(size:9pt)
  set figure(gap:6pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:sg,size:10.5pt,top-edge:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show table.cell:set text(font:sg,size:10.5pt,top-edge:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  set table(stroke:none,inset:(x:4pt,y:3pt),align:center+horizon)
  let stroked=(x,y)=>none
  show figure.where(kind:table):f=>{
    show table:t=>if t.stroke==stroked {t}else {
      let h0=t.children.at(0,default:none)
      if h0!=none and h0.func()==table.header {
        table(columns:t.columns,rows:t.rows,align:t.align,inset:t.inset,stroke:stroked,
          table.header(table.hline(stroke:1pt),..h0.children,table.hline(stroke:.55pt),repeat:true),
          ..t.children.slice(1),table.hline(stroke:1pt))
      }else {t}
    }
    f
  }
  set math.equation(number-align:right+horizon)
  let flow(xs,chap)=if xs.len()>0 {
    let cap(n)=numbering("1-1",chap,n)
    show figure.where(kind:image):set figure(numbering:cap,supplement:[图])
    show figure.where(kind:table):set figure(numbering:cap,supplement:[表])
    set math.equation(numbering:n=>[（#cap(n)）],supplement:[式])
    xs.join()
  }
  if has(b) {
    let run=()
    let ch=0
    let seq=if b.func()==[].func() {b.children}else {(b,)}
    for it in seq {
      if it.func()==heading and it.depth==1 and it.at("outlined",default:true) {
        flow(run,calc.max(1,ch));run=()
        if ch>0 {br()}
        ch+=1
        v(12pt)
        it
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }else {run.push(it)}
    }
    flow(run,calc.max(1,ch))
  }
  let bib=s("bib_entries")
  if has(s("bibliography")) {
    br();[#metadata(none)#ref-mark];v(12pt)
    heading(numbering:none,[参考文献])
    {
      set text(size:10.5pt,top-edge:10.5pt)
      set par(leading:11.5pt,spacing:11.5pt,first-line-indent:0pt,justify:false)
      manual-and-structured-bib(slots,entries:bib)
    }
  }
  let ack=s("acknowledgements")
  if not blind and has(ack) {br();[#metadata(none)#ack-mark];v(12pt);heading(numbering:none,[致　谢]);ack}
  let ap=s("appendix")
  if has(ap) {
    br();[#metadata(none)#app-mark];v(12pt);heading(numbering:none,[附　录])
    set text(size:10.5pt,top-edge:10.5pt)
    set par(leading:11.5pt,spacing:11.5pt)
    show heading:set heading(numbering:none,outlined:false)
    ap
  }
}
