#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  // Put the lower rule on the header row so it repeats with the header.
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=meta.at(k,default:"")
  let p(k)=if named {g(k)} else {""}
  let face=zh-serif+latin-serif
  let next()=pagebreak(weak:true)
  let field(k,v)=grid(columns:(32mm,1fr),align:(left+bottom,center+bottom),
    [#k：],block(width:100%,inset:(bottom:2pt),stroke:(bottom:.55pt),[#v]))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:25.4mm,numbering:none)
  set text(font:face,size:14pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:7.25pt,spacing:7.25pt,first-line-indent:(amount:2em,all:true))
  show heading:set par(first-line-indent:0pt)
  show heading:set text(font:zh-sans+latin-serif,weight:"bold")
  show heading.where(level:1):set text(size:15pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:14pt)
  show heading.where(level:1):h=>pad(left:2em,block(above:7.25pt,below:7.25pt,h))
  show heading.where(level:2):h=>pad(left:2em,block(above:7.25pt,below:7.25pt,h))
  show heading.where(level:3):h=>pad(left:2em,h)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  {
    set par(first-line-indent:0pt)
    v(25pt)
    align(center,text(font:zh-sans,weight:"bold",size:20pt,[湖南第一师范学院信息科学与工程系]))
    v(17pt)
    align(center,text(font:zh-sans,weight:"bold",size:24pt,[课程设计报告]))
    v(35pt)
    align(center,block(width:108mm,{
      for (k,vv) in (("题　　目",meta.title),("学生姓名",names.join("、")),("学　　号",p("student_code")),
        ("专业班级",p("major_class")),("指导教师",p("advisor"))) {
        field(k,vv)
        v(9pt)
      }
      v(35pt)
      align(center,if g("submit_date")!="" {[#g("submit_date")]} else {[　年　　月　　日]})
    }))
  }
  if named and "course-assignment" in slots {
    next()
    align(center,text(font:zh-sans,weight:"bold",size:16pt,[课程设计任务书]))
    slots.at("course-assignment")
  }
  next()
  {
    set heading(numbering:"1.1")
    let body=slots.body
    let nodes=body.fields().at("children",default:(body,))
    let anchor=(context []).func()
    let join-after(i)={
      let n=nodes.at(i,default:[])
      let br=nodes.at(i+1,default:[])
      if n.func()!=heading or n.depth!=3 or br.func()!=parbreak or n.fields().at("label",default:none)!=none {return false}
      let following=nodes.slice(i+2).find(x=>x.func()!=anchor)
      following!=none and following.func() in (text,strong,emph,link)
    }
    for (i,n) in nodes.enumerate() {
      if join-after(i) {
        counter(heading).step(level:3)
        context text(font:zh-sans+latin-serif,weight:"bold",numbering("1.1",..counter(heading).get()) + " " + n.body)
        h(.55em)
      } else if i==0 or not join-after(i - 1) { n }
    }
  }
  if slots.bibliography!=none {
    heading(numbering:none,level:2)[参考文献]
    set text(size:12pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    render-bib(slots.bibliography,leading:6pt,entry-spacing:6pt)
  }
  if "appendix" in slots {slots.appendix}
}
