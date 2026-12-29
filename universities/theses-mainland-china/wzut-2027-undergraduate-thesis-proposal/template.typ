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
  let paper=(paper:"a4",margin:(left:70.9pt,right:56.7pt,top:70.9pt,bottom:70.9pt),header:none,footer:none)
  set document(title:meta.title,author:names)
  set page(..paper)
  set text(font:serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:27pt,spacing:27pt)
  let plain(c)={set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false);c}
  let mid(c)=align(center,plain(c))
  let bold(c,size:14pt)=text(font:serif,size:size,weight:"bold",c)
  let pos(x,y,w,c)=place(top+left,dx:x - 70.9pt,dy:y - 70.9pt,block(width:w,c))
  let fit(w,limit,c)=context {
    let sizes=(14pt,13pt,12pt,11pt,10pt,9pt,8pt,7pt)
    let sz=sizes.find(s=>measure(text(size:s,c),width:w).height<=limit)
    mid(text(size:if sz==none{7pt}else{sz},c))
  }
  page(..paper,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    pos(97.1pt,70.85pt,415.3pt,image("wordmark.png",alt:"温州理工学院校徽及中英文校名",width:415.3pt,height:215.15pt))
    pos(70.9pt,313pt,467.7pt,mid(bold([本科毕业设计（论文）],size:26pt)))
    pos(70.9pt,407pt,467.7pt,mid(bold([开题报告],size:26pt)))
    let fields=(
      ([题　　目：],meta.title),([学　　院：],get("school")),
      ([专　　业：],get("major")),([班　　级：],private("student_class")),
      ([姓　　名：],names.join("、")),([学　　号：],private("student_id")),
      ([指导教师：],private("advisor")),([职　　称：],private("advisor_rank")),
    )
    for (i,(l,v)) in fields.enumerate(){
      let y=521.9pt + i*34pt
      pos(117.2pt,y,80pt,bold(l,size:15pt))
      pos(210.2pt,y + 19.4pt,300.4pt,line(length:100%,stroke:1.5pt))
      pos(210.2pt,y - 8pt,300.4pt,fit(300.4pt,25pt,v))
    }
  })
  let label(c)=block(sticky:true,width:100%,above:0pt,below:10pt,plain(bold(c)))
  let frame(w,x,stroke,min,c)=pad(left:x,block(width:w,breakable:true,stroke:stroke,inset:(x:5.5pt,y:10pt),above:0pt,below:0pt,{
    context {
      let left=calc.max(0pt,min - measure(c,width:w - 11pt).height - 20pt)
      c
      v(left)
    }
  }))
  let contents(n,k)={
    counter(heading).update(0)
    slot(k)
  }
  set heading(numbering:(..nums)=>{
    let n=nums.pos()
    if n.len()==1 {numbering("1",n.first())}
    else if n.len()==2 {[（#numbering("一",n.last())）]}
    else if n.len()==3 {str(n.last())+"."} else {numbering("1.1",..n.slice(2))}
  })
  show heading: hd=>context {
    let n=if hd.numbering==none {[]} else {[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(.45em)]}
    block(sticky:true,above:12pt,below:12pt,pad(left:21pt,plain(bold(n+hd.body,size:12pt))))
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
  pos(70.9pt,77pt,467.7pt,mid(text(size:16pt)[温州理工学院本科毕业设计（论文）开题报告]))
  v(32pt)
  frame(460.7pt,3.5pt,1.5pt,632.2pt,{
    label([一、选题的背景与意义])
    contents(1,"body")
  })
  pagebreak(weak:true)
  frame(439.5pt,14.1pt,1.5pt,686.05pt,{
    label([二、研究的基本内容与拟解决的主要问题])
    contents(2,"main-problems")
  })
  pagebreak(weak:true)
  let line-rule=line(length:100%,stroke:.5pt)
  frame(439.5pt,14.1pt,1.5pt,0pt,{
    let top-content={label([三、研究的方法与技术路线]);contents(3,"technical-route")}
    context {
      let fill=calc.max(0pt,317.55pt - measure(top-content,width:428.5pt).height)
      top-content
      v(fill)
    }
    line-rule
    v(9pt)
    label([四、研究的总体安排与进度])
    let plan=slot("schedule")
    let cols=(164.5pt,1fr)
    let grid-plan(cells)=grid(columns:cols,row-gutter:13pt,align:center+horizon,..cells)
    if plan==[]{
      block(breakable:false,plain(grid-plan(([时间],[任务],[],[],[],[]))))
    }else{
      let get-cells(children)=children.map(c=>{
        if c.func()==table.header or c.func()==table.footer{c.children.map(e=>if e.func()==table.cell{e.body}else{e})}
        else if c.func()==table.hline or c.func()==table.vline{()}
        else{(if c.func()==table.cell{c.body}else{c},)}
      }).flatten()
      show table: t=>grid-plan(get-cells(t.children))
      plain(plan)
    }
    v(203pt)
  })
  pagebreak(weak:true)
  v(16.4pt)
  frame(439.5pt,14.1pt,1.5pt,0pt,{
    let b={
      label([五、主要参考文献])
      if (slots.at("bibliography", default: none) not in (none, [], [ ])){
        plain(render-bib(slots.bibliography,size:10.5pt,leading:9pt,entry-spacing:9pt))
      }
    }
    context {
      let fill=calc.max(0pt,(if blind{118pt}else{330pt}) - measure(b,width:428.5pt).height)
      b
      v(fill)
    }
    if not blind {
      line-rule
      v(3pt)
      let keep-right(c)=grid(columns:(52%,auto),[],plain(c))
      context block(breakable:measure(slot("advisor-opinion"),width:428.5pt).height>550pt,{
        plain(text(font:zh-kai,size:14pt)[指导教师审核意见：])
        slot("advisor-opinion")
        v(116pt)
        keep-right(text(font:zh-kai,size:14pt)[签名：])
        v(-9pt)
        keep-right(text(font:zh-kai,size:14pt)[年　月　日])
      })
    }
  })
}
