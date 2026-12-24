
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name)}else {()}
  let param(k,priv:false)={
    let v=meta.at(k,default:none)
    if v==none or (priv and not named) {""}else {str(v)}
  }
  let get(k)=slots.at(k,default:none)
  let existing(x)=x not in (none,"",[],[ ])
  let margin=(left:30mm,right:25mm,top:25mm,bottom:20mm)
  let physical=<shupl-first>
  let br()=pagebreak(weak:true)
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:margin,header:none,footer:none)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:(amount:24pt,all:true),justify:true)
  let center-strong(t,size:15pt,font:zh-sans)=align(center,text(font:font,size:size,top-edge:size,weight:"bold",t))
  let labels=(
    ("二级学院",param("college",priv:true)),
    ("专业班级",param("major_class",priv:true)),
    ("学生姓名",authors.join("、")),
    ("学　　号",param("student_id",priv:true)),
    ("校内指导老师",param("supervisor",priv:true)),
    ("行业指导老师",param("industry_advisor",priv:true))
  )
  if named {
    {
      set page(margin:(left:90pt,right:90pt,top:133.1pt,bottom:42.5pt))
      set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
      set text(font:zh-sans,size:22pt,top-edge:22pt)
      align(center,image("shupl-wordmark.png",width:348.5pt))
      v(41.5pt)
      align(center,text(size:36pt,top-edge:36pt,[毕#h(54pt)业#h(54pt)论#h(54pt)文]))
      let titled(label,val)=grid(columns:(135pt,1fr),align:left+top,inset:0pt,label,
        block(width:100%,stroke:(bottom:0.65pt),val))
      let entries={
        titled([论文题目],text(size:22pt,meta.title))
        v(20pt)
        for (lab,val) in labels {
          titled(lab,val)
          v(10pt)
        }
      }
      context {
        let fields=measure(block(width:415pt,entries)).height
        v(calc.max(36pt,calc.min(165pt,496pt - fields)))
      }
      entries
    }
  }
  let numbering-law(..args)={
    let ns=args.pos()
    if ns.len()==1 {numbering("一、",ns.last())}
    else if ns.len()==2 {numbering("（一）",ns.last())}
    else if ns.len()==3 {numbering("1．",ns.last())}
    else {numbering("（1）",ns.last())}
  }
  set heading(numbering:numbering-law)
  set footnote(numbering:i=>context{
    let notes=query(footnote)
    let this=notes.at(i - 1,default:none)
    let n=if this==none {1}else {notes.slice(0,i).filter(x=>x.location().page()==this.location().page()).len()}
    if n<=20 {str.from-unicode(0x2460 + n - 1)}else {numbering("（1）",n)}
  })
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set footnote.entry(separator:line(length:80pt,stroke:0.5pt))
  set math.equation(numbering:"(1)")
  show figure.where(kind:image): it=>block(above:7pt,below:7pt,it)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt)
  let row(it)=context {
    let el=it.element
    let at=el.location()
    let start=query(physical).first().location().page()
    let num=at.page() - start + 1
    let pre=if el.numbering==none {[]}
      else {[#numbering(el.numbering,..counter(heading).at(at))#h(.5em)]}
    set text(font:zh-serif,size:14pt,top-edge:14pt,overhang:false)
    set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
    block(width:100%,above:0pt,below:7pt,link(at,[
      #h(if el.depth==2 {28pt}else {0pt})#pre#el.body#box(width:1fr,repeat(text(font:latin-serif,[.]),gap:0.5pt))#num
    ]))
  }
  context if query(heading.where(outlined:true)).len()>0 {
    center-strong([目　　录],size:18pt)
    v(16pt)
    {
      show outline.entry:row
      outline(title:none,depth:2)
    }
  }
  set page(margin:margin,header:none,footer-descent:18%,footer:context {
    let first=query(physical).first().location().page()
    let v=here().page() - first + 1
    if v>=1 {align(center,text(font:latin-serif,size:10.5pt,str(v)))}
  })
  [#metadata(none)#physical]
  let special(t,size:15pt,font:zh-sans)={
    show heading: it=>center-strong(it.body,size:size,font:font)
    heading(level:1,numbering:none,t)
  }
  let summary(k,title,kw,key,en:false)={
    let body=get(k)
    if existing(body) {
      if en {br()}
      if en {special(title,size:18pt,font:latin-serif)}else {special(title)}
      v(13.5pt)
      if en {set text(font:latin-serif)}
      body
      let words=meta.at(kw,default:none)
      if existing(words) {
        block(width:100%,above:7pt,below:0pt,[
          #set par(first-line-indent:(amount:if en {24pt}else {30pt},all:true),justify:false)
          #text(font:if en {latin-serif}else {zh-sans},size:if en {18pt}else {15pt},weight:"bold",key)#words.replace(regex("[,，;；] *"),if en {"; "}else {"；"})
        ])
      }
    }
  }
  center-strong(meta.title,size:22pt)
  if existing(get("abstract")) {v(18pt)}
  summary("abstract",[摘要],"keywords",[关键词：])
  summary("abstract-en",[ABSTRACT],"keywords_en",[Key words: ],en:true)
  let body=get("body")
  if existing(body) {
    if existing(get("abstract-en")) or existing(get("abstract")) {br()}else {v(15pt)}
    show heading: it=>{
      let level=it.depth
      let sz=if level==1 {15pt}else if level==2 {14pt}else {12pt}
      let font=if level<=2 {zh-sans}else {zh-serif}
      block(sticky:true,above:8pt,below:7pt,inset:(left:2 * sz),{
        set par(first-line-indent:0pt,justify:false)
        text(font:font,size:sz,top-edge:sz,weight:if level<=3 {"bold"}else {"regular"},it)
      })
    }
    body
  }
  let bib=slots.at("bib_entries",default:())
  if slots.bibliography not in (none,[],[ ]) {
    special([参考文献])
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    slots.at("bib_manual", default: none)
    oni-bib-default(entries:bib)
  }
  if named and existing(get("acknowledgements")) {
    v(18pt)
    special([谢辞])
    get("acknowledgements")
    let date=param("acknowledgement_date",priv:true)
    if date!="" {align(right,text(font:zh-serif,size:14pt,weight:"bold",date))}
  }
  if existing(get("appendix")) {
    v(12pt)
    special([附录])
    set heading(numbering:none,outlined:false)
    get("appendix")
  }
}
