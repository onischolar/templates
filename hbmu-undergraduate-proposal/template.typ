#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let get(k)=meta.at(k,default:"")
  let priv(k)=if named {get(k)} else {""}
  let s(k)=slots.at(k,default:[])
  let face=zh-serif+latin-serif
  let next()=pagebreak(weak:true)
  let field(k,v)=grid(columns:(58pt,1fr),align:(left+bottom,center+bottom),
    [#k],block(width:100%,stroke:(bottom:.55pt),inset:(bottom:2pt),[#v]))
  let boxed(t,c,min:0pt,blank:false)=block(width:100%,stroke:.4pt,inset:(left:26pt,right:12pt,y:4pt),
    above:0pt,below:0pt,breakable:true,{
      block(above:0pt,below:6pt,text(size:10.5pt,t))
      c
      if blank and min>0pt {v(min)}
    })
  let sign(t)=block(breakable:false,[#t：#linebreak()年　　月　　日])
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:84pt,top:72.5pt,bottom:72pt),numbering:none)
  set text(font:face,size:10.5pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:4pt,spacing:4pt)
  show heading:set text(font:face,size:10.5pt,weight:"bold")
  show heading:set block(above:6pt,below:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  {
    set text(size:14pt)
    v(105pt)
    align(center,text(size:26pt,weight:"bold",tracking:13pt,[湖北医药学院]))
    v(11pt)
    align(center,text(size:26pt,weight:"bold",[本科毕业论文（设计）开题报告]))
    v(128pt)
    align(center,block(width:240pt,{
      for (k,vv) in (("题　　目",meta.title),("姓　　名",names.join("、")),("学　　号",priv("student_code")),
        ("专业年级",get("major_year")),("指导教师",priv("advisor")),("职　　称",priv("advisor_title"))) {
        field(k,vv)
        v(7pt)
      }
    }))
    v(1fr)
    align(center,if get("report_date")=="" {[年　　　月　　　日]} else {[#get("report_date")]})
    v(51pt)
  }
  next()
  boxed([1．本课题的研究目的及意义],s("proposal-aim"),min:322pt,blank:"proposal-aim" not in slots)
  boxed([2．已了解的本课题国内外研究现状],s("proposal-background"),min:322pt,blank:"proposal-background" not in slots)
  next()
  boxed([3．本课题的研究内容],slots.body)
  boxed([4．本课题研究的实施方案、进度安排],s("proposal-method"),min:96pt,blank:"proposal-method" not in slots)
  if slots.bibliography!=none or named {
    next()
    boxed([5．已查阅的主要参考文献],if slots.bibliography!=none {render-bib(slots.bibliography)})
  }
  if "appendix" in slots {slots.appendix}
  if named {
    boxed([指导教师意见],{
      s("advisor-opinion")
      if "advisor-opinion" not in slots {v(108pt)}
      sign("签名")
    })
    boxed([学院和系部审核意见（√）],{
      [1．通过（　　）　2．完善后通过（　　）　3．不通过（　　）]
      s("department-review")
      v(10pt)
      sign("负责人")
    })
  }
}
