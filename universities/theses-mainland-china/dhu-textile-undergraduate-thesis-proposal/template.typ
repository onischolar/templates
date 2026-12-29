#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let serif=latin-serif+zh-serif
  let blind=meta.is_blind
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let private(k)=if blind {""}else{get(k)}
  let names=if blind {()}else{meta.authors.map(a=>a.name)}
  let paper=(paper:"a4",margin:(left:89.85pt,right:89.85pt,top:72pt,bottom:72pt),header:none,footer:none)
  set document(title:meta.title,author:names)
  set page(..paper)
  set text(font:serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:21.05pt,spacing:21.05pt)
  let plain(c)={set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false);c}
  let mid(c)=align(center,plain(c))
  let right(c)=grid(columns:(1fr,auto),[],plain(c))
  let black(c,size:14pt)=text(font:zh-sans,size:size,weight:"bold",c)
  let pos(x,y,w,c)=place(top+left,dx:x - 89.85pt,dy:y - 72pt,block(width:w,c))
  let fit(w,limit,c)=context {
    let sizes=(16pt,15pt,14pt,13pt,12pt,11pt,10pt,9pt,8pt)
    let sz=sizes.find(s=>measure(text(size:s,c),width:w).height<=limit)
    mid(text(size:if sz==none{8pt}else{sz},c))
  }
  page(..paper,{
    set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt,justify:false)
    pos(177.7pt,150.65pt,244.95pt,image("wordmark.png",alt:"东华大学校徽及中英文校名",width:244.95pt,height:74.7pt))
    pos(89.85pt,303.5pt,415.6pt,mid(text(font:serif,size:22pt,weight:"bold")[毕业论文（设计）开题报告书]))
    let fields=(
      ([课 题 名 称 ：],meta.title),
      ([学　　　院 ：],"纺织学院"),([专　　　业 ：],get("major")),
      ([姓　　　名 ：],names.join("、")),([学　　　号 ：],private("student_id")),
      ([指 导 教 师 ：],private("advisor")),
    )
    for (i,(l,v)) in fields.enumerate(){
      let y=443pt+i*39.85pt
      pos(125pt,y,118.5pt,mid(text(size:16pt,l)))
      pos(249.65pt,y+28.9pt,226.8pt,line(length:100%,stroke:1.5pt))
      pos(249.65pt,y - 4pt,226.8pt,fit(226.8pt,27pt,v))
    }
    pos(89.85pt,736pt,415.6pt,mid(text(size:16pt,weight:"bold",if private("report_date")==""{[二〇　年　月　日]}else{[#private("report_date")]})))
  })
  let label(c,size:12pt)=block(sticky:true,width:100%,above:0pt,below:8pt,plain(black(c,size:size)))
  let frame(c)=pad(left:-5.35pt,right:-5.35pt,block(width:426.3pt,stroke:.5pt,inset:(x:5.35pt,y:8pt),above:0pt,below:0pt,breakable:true,c))
  let foot=context{
    let q=query(<dhu-start>)
    if q.len()>0 {mid(text(font:latin-serif,size:9pt,str(here().page() - q.first().location().page() + 1)))}
  }
  set page(footer:foot,footer-descent:21pt)
  [#metadata(none)<dhu-start>]
  if not blind{
    frame({
      label([一、指导教师意见（包括学生出勤情况、课题研究进度、开题报告完成情况等）：],size:11.75pt)
      slot("advisor-opinion")
      v(230pt)
      right([签字：　　　　日期：])
    })
    frame({
      label([二、开题答辩小组意见（包括课题研究进度、开题报告完成情况等）：])
      slot("panel-opinion")
      v(155pt)
      block(breakable:false,above:0pt,below:0pt,{
        let tick(k)=if get("decision")==k{[☑]}else{[□]}
        plain([#tick("agreed")同意开题　　#tick("not_agreed")不同意开题])
        v(15pt)
        label([建议：])
        slot("recommendation")
        v(10pt)
        right([开题答辩组长签字：　　　日期：])
      })
    })
  }
  frame({
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:20.7pt,spacing:20.7pt,justify:false)
    par([#black([三、开题报告],size:10.5pt) 采用学院统一要求，按下列分节撰写。开题报告打印在 A4 纸上，装订在本页之后。])
    par([#black([四、安全风险分析表],size:10.5pt) 装订在开题报告之后。])
  })
  block(sticky:true,width:100%,above:21pt,below:30pt,mid(black(meta.title,size:16pt)))
  let group(n,c)=label([#n、#c],size:14pt)
  set heading(numbering:"1.1")
  show heading: hd=>context {
    let n=if hd.numbering==none {[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(.4em)]}
    block(sticky:true,above:9pt,below:9pt,plain(text(size:12pt,n+hd.body)))
  }
  show figure.where(kind:image): f=>context {
    if f.placement==none {block(above:9pt,below:9pt,f)}
    else {set place(clearance:calc.max(9pt,place.clearance.to-absolute()));f}
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(above:9pt,below:9pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt)
  let sections=((1,[研究背景及意义],"body"),(2,[研究现状],"state-of-research"),(3,[研究内容],"study-content"),(4,[技术路线],"technical-route"),(5,[关键技术介绍],"key-techniques"),(6,[要解决的技术问题],"technical-questions"))
  for (n,c,k) in sections {
    group(n,c)
    slot(k)
    v(10pt)
  }
  group(7,[日程安排])
  pad(left:-5.35pt,right:-5.35pt,{
    let sc=slot("schedule")
    let cols=(95.4pt,207pt,124pt)
    let schedule-table(..cells)=table(columns:cols,rows:31.7pt,stroke:.5pt,align:center+horizon,..cells)
    if sc==[] {
      block(breakable:false,plain(schedule-table(
        table.header(black([序号]),black([各阶段名称]),black([起止日期])),
        ..range(1,5).map(x=>(str(x),[],[])).flatten())))
    } else {
      show table: t=>if t.columns==cols {t}else{context{
        let wanted=schedule-table(..t.children)
        if measure(wanted,width:426.4pt).height<=260pt {block(breakable:false,plain(wanted))}
        else{plain(wanted)}
      }}
      sc
    }
  })
  v(8pt)
  group(8,[参考文献])
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    plain(render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt))
  }
}
