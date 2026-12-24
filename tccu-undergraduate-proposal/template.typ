#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let who = if named {meta.authors.map(a=>a.name)} else {()}
  let song = latin-serif.slice(0,2)+zh-serif+latin-serif
  let hei = zh-sans+latin-sans
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let n(..a) = {let p=a.pos(); let k=p.last()
    if p.len()==1 {[#numbering("一",k)、]} else if p.len()==2 {[（#numbering("一",k)）]} else if p.len()==3 {[#k.]} else {[（#k）]}
  }
  let fmt(l,c)=if c!=none { heading(level:1)[#l];c }
  let select(v, lbl, k)=[#(if v==k {[☒]} else {[□]})#lbl]
  set document(title:meta.title,author:who)
  set page(paper:"a4",margin:25mm)
  set text(font:song,size:10.5pt,lang:"zh",region:"CN",top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:true)
  set heading(numbering:n)
  show heading: set text(font:song,size:12pt,weight:"bold")
  show heading: set block(above:7.85pt,below:0pt)
  show heading: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show heading: h => block(inset:(left:6pt),h)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  align(center,{
    v(0pt)
    image("school-name.png",width:250pt)
    v(52pt)
    block(text(font:song,size:26pt,weight:"bold")[本科毕业论文开题报告])
    v(55pt)
    block(text(font:hei,size:18pt,meta.title))
    v(100pt)
    let entries = (([学　院],g("department")),([学生姓名],who.join("、")),([专　业],g("major")),
      ([班　级],g("group")),([学　号],if named {g("student_no")} else {""}),
      ([指导教师],if named {g("supervisor")+"　"+g("supervisor_rank")} else {""}))
    set text(size:14pt)
    block(width:115mm,grid(columns:(28mm,1fr),row-gutter:8pt,align:left,..entries.map(x=>(x.first(),
      block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),x.last()))).flatten()))
    v(12mm)
    [#g("date")]
    v(.35fr)
  })
  pagebreak(weak:true)
  let origin=g("proposal_origin")
  let choices=("research","industry","laboratory","practice","theory","other")
  let captions=([科研],[生产],[实验室建设],[社会实践],[理论研究],[其它])
  let options=choices.zip(captions).map(x=>select(origin,x.last(),x.first())).join(h(.6em))
  table(columns:(26mm,1fr), align:(center,left), inset:(x:5pt,y:6pt),stroke:.5pt,
    strong[题目名称],meta.title,strong[题目性质],
    [#select(g("proposal_kind"),[论文],"thesis") #h(1cm) #select(g("proposal_kind"),[设计],"design")],
    strong[题目来源],options)
  let bordered(label,data)=if data!=none{
    block(width:100%,stroke:.5pt,inset:7pt,breakable:true,{heading(level:1)[#label];data})
  }
  bordered([选题背景及研究意义],s("background"))
  bordered([论文框架及主要内容],s("framing"))
  bordered([本课题的操作步骤],s("procedure"))
  slots.body
  if slots.at("bibliography",default:none) not in (none,[]){bordered([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:3pt,entry-spacing:3pt))}
  if s("appendix") != none { heading(numbering:none,outlined:false)[附录];slots.appendix }
  if named {
    pagebreak(weak:true)
    if g("review_pdf") != "" { oni-embed-pdf-pages(g("review_pdf")) }
    else {
      let card(label, data, designee)=block(inset:8pt,width:100%,stroke:.5pt,breakable:true, {
        strong(label)
        v(8pt)
        if data != none {data} else {v(27mm)}
        align(right,[#designee：（签名）　年　月　日])
      })
      card([指导教师意见：],s("supervisor-review"),[指导教师])
      card([专业负责人意见：],s("director-review"),[专业负责人])
    }
  }
}
