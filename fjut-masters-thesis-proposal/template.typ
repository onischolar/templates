#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let n=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=str(meta.at(k,default:""))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let sf=(..latin-serif,..zh-serif)
  let hf=(..latin-serif,..zh-sans)
  let fang=(..latin-serif,..zh-fangsong)
  let kf=(..latin-serif,..zh-kai)
  let p=(paper:"a4",margin:(x:56.8pt,y:69pt),header:none,footer:none)
  let cover=(paper:"a4",margin:(x:72pt,y:68pt),header:none,footer:none)
  let t(c,size:12pt,font:sf,b:false)=text(c,font:font,size:size,weight:if b{"bold"}else{"regular"})
  let rule(c)=block(width:100%,stroke:(bottom:.55pt),inset:(bottom:2pt),align(center,t(c,size:14pt,font:kf)))
  let tick(v,k)=if v==k{[■]}else{[□]}
  let verdict=[#tick(g("verdict"),"pass")通过　#tick(g("verdict"),"fail")不通过]
  let field(label,c,min)={
    block(sticky:true,above:0pt,below:7pt,strong(label))
    grid(columns:(0pt,1fr),align:left+top,box(width:0pt,height:min),c)
  }
  let sig(l)=block(width:100%,breakable:false,[
    #l 签字：　　　　　　　　#h(1fr)年　　月　　日
  ])
  set document(title:meta.title,author:n)
  set page(..p)
  set text(font:sf,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
  page(..cover,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    v(96pt);align(center,image("official-wordmark.png",width:295pt))
    v(107pt);align(center,t([硕士研究生学位论文开题报告],size:26pt,font:hf,b:true))
    v(91pt)
    align(center,block(width:250pt,grid(columns:(81pt,1fr),row-gutter:11pt,column-gutter:7pt,align:left+bottom,
      t([学　　院],size:14pt),rule(g("faculty")),t([姓　　名],size:14pt),rule(n.join("、")),
      t([学　　号],size:14pt),rule(safe("student_id")),t([导　　师],size:14pt),rule(safe("mentor")),
      t([专　　业],size:14pt),rule(g("major")),t([研究方向],size:14pt),rule(g("direction")))))
    v(1fr);align(center,t([福建理工大学研究生处],size:14pt))
    v(7pt);align(center,t(if g("cover_date")==""{[二〇　　年　　月]}else{g("cover_date")},size:14pt))
    v(7pt)
  })
  set heading(numbering:"1.1")
  show heading:h=>context{
    let q=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.65em)]}
    block(sticky:true,above:7pt,below:6pt,strong(q+h.body))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:5pt,spacing:5pt)
  show figure.caption:set text(size:10.5pt)
  let span(c)=table.cell(colspan:4,c)
  table(columns:(65pt,1fr,71pt,1fr),stroke:.65pt,inset:6pt,align:left+top,
    [论文题目],table.cell(colspan:3,meta.title),
    [报告时间],if g("report_date")==""{[年　月　日]}else{g("report_date")},[报告地点],g("report_place"),
    span(field([一、论文选题依据],s("background"),134pt)),
    span(field([二、论文的研究内容、研究目标，以及拟解决的关键问题],s("body"),147pt)),
    span(field([三、拟采取的研究方案及可行性分析],s("method"),147pt)),
    span(field([四、本课题的特色与创新之处],s("innovation"),112pt)),
    span({
      strong([五、参考文献]);v(6pt)
      if has("bibliography") and slots.at("bib_entries",default:()).len()>0{
        render-bib(s("bibliography"),size:10.5pt,leading:7pt,entry-spacing:7pt)
      }else{v(99pt)}
    }))
  if not meta.is_blind{
    pagebreak(weak:true)
    let opinion(h,k,signature,pass:false)=table(columns:(77pt,1fr),align:left+top,stroke:.65pt,inset:6pt,
      align(center,h),{field([],s(k),100pt);if pass{[开题结论：#verdict];v(7pt)};sig(signature)})
    opinion([指导教师意见],"mentor-opinion",[导师])
    table(columns:(77pt,75pt,55pt,64pt,1fr,54pt),stroke:.65pt,align:center+horizon,inset:5pt,
      table.cell(rowspan:5,[评审专家组组成]),[组长姓名],[职称],[硕导／博导],[工作单位],[签字],
      ..range(5).map(_=>v(11pt)),
      [成员姓名],[职称],[硕导／博导],[工作单位],[签字],..range(10).map(_=>v(11pt)))
    opinion([评审专家组意见],"committee-opinion",[组长],pass:true)
    opinion([学院意见],"faculty-opinion",[分管领导])
  }
  if has("appendix"){heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}
