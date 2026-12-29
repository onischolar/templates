#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in ([],none)
  let w=m("title")
  let a=m("author")
  let anon=m("is_blind")==true
  let no-indent=(amount:0pt,all:true)
  let plain(x)={set par(first-line-indent:no-indent,justify:false);x}
  let mid(x)=align(center,plain(x))
  let bold(x,z:14pt)=text(font:zh-sans,size:z,weight:"bold",x)
  let bod=7.5pt
  let br()=pagebreak(weak:true)
  set document(title:w,author:if anon or a==""{()}else{(a,)})
  set page(paper:"a4",margin:(left:25mm,right:20mm,top:25mm,bottom:25mm),header:none,footer:none)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:.9em,bottom-edge:-.1em)
  set par(first-line-indent:(amount:24pt,all:true),leading:bod,spacing:bod,justify:true)
  if not anon{
    set par(first-line-indent:no-indent,leading:3pt,spacing:3pt,justify:false)
    let cover(compact:false)={
    mid(image("assets/cover-mark.png",alt:"温州理工学院校徽及中英文校名",width:415.3pt))
    v(21pt)
    mid(bold([本科毕业设计（论文）],z:26pt))
    v(if compact{36pt}else{60pt})
    mid(bold([任务书],z:26pt))
    v(if compact{45pt}else{86pt})
    for (k,val) in (([题　目：],w),([学　院：],m("school")),([专　业：],m("major")),([班　级：],m("group")),([姓　名：],a),
      ([学　号：],m("student_id")),([指导教师：],m("advisor")),([职　称：],m("advisor_rank"))){
      pad(left:46.5pt,right:42pt, grid(columns:(90pt,1fr),align:(left,center),
        bold(k,z:15pt),
        block(width:100%,stroke:(bottom:.8pt),inset:(bottom:2pt),mid(text(size:14pt,weight:"bold",val)))))
      v(if compact{6pt}else{12pt})
    }}
    context if measure(cover()).height > 247mm {cover(compact:true)}else{cover()}
    br()
  }
  mid(text(font:zh-sans,size:16pt)[温州理工学院本科毕业设计（论文）任务书])
  v(1pt)
  let h1(x)=block(width:100%,sticky:true,above:8pt,below:8pt,plain(bold(x)))
  show raw.where(block:true):oni-raw-block
  let contents(x)={
    let patterns(..ns)={
      let vs=ns.pos()
      numbering(("（一）","1. ","（1）","①").at(calc.min(vs.len() - 1,3)),vs.last())
    }
    set heading(numbering:patterns)
    show heading:it=>{
      let lv=it.level
      let f=if lv==1{zh-sans}else{zh-serif}
      block(width:100%,above:7.5pt,below:7.5pt,sticky:true,pad(left:24pt,plain(text(font:f,weight:"bold",it))))
    }
    x
  }
  let zone(stock,top:none,referee:false)=block(width:100%,above:0pt,below:0pt,breakable:not referee,
    stroke:(top:top,bottom:.75pt,left:1.5pt,right:1.5pt),inset:(left:5pt,right:5pt,top:4pt,bottom:7pt),stock)
  zone(top:1.5pt,{
    h1([一、主要任务与目标：])
    contents(s("body"))
  })
  zone({
    h1([二、主要内容与基本要求：])
    if has("requirements"){counter(heading).update(0);contents(s("requirements"))}
  })
  zone({
    h1([三、计划进度：])
    let no-grid=(x,y)=>none
    if has("schedule"){
      show table:set align(center)
      show table:it=>if it.stroke==no-grid{it}else{table(columns:(1fr,2fr),align:center+horizon,stroke:no-grid,inset:(x:5pt,y:7.5pt),..it.children)}
      show table.cell:set par(first-line-indent:no-indent,leading:11.4pt,spacing:11.4pt,justify:false)
      s("schedule")
    }else{
      align(center,table(columns:(155pt,1fr),align:center+horizon,stroke:no-grid,inset:7pt,
        table.header([时间],[任务]),[],[]))
    }
  })
  zone({
    h1([四、主要参考文献：])
    if has("bibliography"){render-bib(s("bibliography"),size:10.5pt,leading:6.56pt,entry-spacing:6.56pt,hanging-indent:0pt)}
  })
  let note()=block(above:6pt,plain(text(size:10.5pt)[注：任务书必须由指导教师和学生互相交流后，由指导老师填写并提交学生所在教学单位毕业设计（论文）领导小组审核后发给学生。]))
  if not anon{
    let dt(k)=if m(k)==""{[　　年　　月　　日]}else{[#m(k)]}
    let opinion(l,d,content:[])=zone(referee:true,[
      #plain(text(font:zh-sans,size:14pt,l))
      #content
      #v(14pt)
      #align(right,plain([签名：#box(width:75pt)　#dt(d)]))
    ])
    zone(referee:true,[
      #plain(text(font:zh-sans,size:14pt)[指导教师（签名）：])
      #v(21pt)
      #align(right,plain(dt("advisor_date")))
    ])
    opinion([系（教研室）意见：],"department_date",content:if has("department-opinion"){s("department-opinion")}else{[]})
    block(breakable:false,{opinion([学院审核意见：],"school_date",content:if has("school-opinion"){s("school-opinion")}else{[]});note()})
  }else{note()}
}
