#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  // Put the lower rule on the header row so it repeats with the header.
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let g(k) = meta.at(k, default: "")
  let private(k) = if named { g(k) } else { "" }
  let s(k) = slots.at(k,default:[])
  let next() = pagebreak(weak:true)
  let face = zh-serif + latin-serif
  let lead(title) = text(weight:"bold",[【#title】])
  let field(label,val,w:66pt) = [#label：#box(width:w,stroke:(bottom:.5pt),inset:(bottom:2pt),[#val])]
  let school() = align(center,text(font:zh-kai,size:26pt,weight:"bold",[南昌航空大学]))
  let key() = align(left,[#field("学号",private("student_code")) #field("姓名",names.join("、"),w:104pt)])
  let sheet(title, c, cap:[], floor:0pt) = {
    block(width:100%,inset:8pt,stroke:.55pt,breakable:true,{
      cap
      lead(title)
      v(6pt)
      c
      if floor > 0pt { v(floor) }
      v(1fr)
    })
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:20mm,right:20mm,top:20mm,bottom:22mm),
    header-ascent:4pt,footer-descent:6pt,
    header:align(center,text(size:9pt,[大 学 物 理 实 验 中 心 #link("http://pec.nchu.edu.cn")[http://pec.nchu.edu.cn]])),
    footer:context align(center,text(size:9pt,[第 #counter(page).get().first() 页 共 #counter(page).final().first() 页【节约纸张，A4 正反面打印】])))
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:3pt,spacing:3pt)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:9pt,below:5pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  grid(columns:(25mm,1fr,23mm),align:(left,center,right),gutter:6pt,
    block(height:24mm,width:100%,stroke:.5pt,inset:6pt,[得分：]),
    {school(); v(5pt); align(center,text(size:20pt,weight:"bold",[物 理 实 验 报 告]))},
    block(height:22mm,width:100%,stroke:.5pt,inset:5pt,align(center+horizon,[二维码 粘贴处])))
  v(8pt)
  align(left,field("实验名称",meta.title,w:385pt))
  v(3pt)
  align(left,[实验时间：第 #box(width:18pt,[#private("experiment_week")]) 周星期 #box(width:24pt,[#private("experiment_day")])
    （#private("experiment_shift")） #field("座位号",private("seat"),w:36pt)])
  v(3pt)
  align(left,grid(columns:(1fr,1fr,1.18fr,1fr),gutter:4pt,
    field("班级",private("class_name"),w:70%),field("学号",private("student_code"),w:70%),
    field("姓名",names.join("、"),w:74%),field("教师",private("supervisor"),w:70%)))
  v(4pt)
  block(width:100%,inset:8pt,stroke:.55pt,breakable:true,{
    lead("实验目的、仪器")
    v(6pt)
    s("lab-purpose")
    if "lab-purpose" not in slots { v(52pt) }
  })
  sheet("实验原理",s("lab-principle"))
  next()
  sheet("实验原理和操作步骤",s("lab-procedure"))
  next()
  school()
  align(center,text(size:19pt,weight:"bold",[物理实验原始数据记录纸]))
  sheet("原始实验数据记录处（表格在实验前自行拟好）",s("lab-raw-data"),
    cap:{key(); align(right,[教师签字处： #line(length:30mm,stroke:.5pt)]); v(6pt)})
  next()
  sheet("坐标纸粘贴处（没有作图要求的不要粘贴）",s("lab-plot"))
  next()
  sheet("实验数据处理", {
    slots.body
    if "appendix" in slots { slots.appendix }
    if slots.bibliography != none { render-bib(slots.bibliography) }
  },cap:{key();v(6pt)})
  next()
  block(width:100%,inset:8pt,stroke:.55pt,breakable:true,{
    key()
    v(6pt)
    lead("思考题")
    v(6pt)
    s("lab-questions")
    if "lab-questions" not in slots { v(110mm) }
  })
  sheet("总结",s("lab-summary"))
}
