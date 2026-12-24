
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=meta.at(k,default:"")
  let p(k)=if named {g(k)} else {""}
  let s(k)=slots.at(k,default:[])
  let face=zh-serif+latin-serif
  let next()=pagebreak(weak:true)
  let sect(t)=block(above:12pt,below:9pt,pad(left:2em,text(font:zh-sans,size:15pt,weight:"bold",t)))
  let field(k,v)=grid(columns:(72pt,1fr),align:(left+bottom,center+bottom),
    [#k],block(width:100%,stroke:(bottom:.55pt),inset:(bottom:2pt),[#v]))
  let form(x)=block(width:100%,breakable:true,above:0pt,below:0pt,stroke:.45pt,inset:6pt,x)
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:30mm,right:25mm,top:30mm,bottom:25mm),numbering:none)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:9pt,spacing:9pt,first-line-indent:(amount:2em,all:true))
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:9pt,below:9pt)
  show heading.where(level:1):set text(font:zh-sans,weight:"bold",size:15pt)
  show heading.where(level:2):set text(font:zh-sans,weight:"bold",size:14pt)
  show heading.where(level:3):set text(font:face,weight:"bold",size:12pt)
  show heading:h=>pad(left:2em,h)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  {
    set par(first-line-indent:0pt)
    v(45pt)
    align(center,image("wordmark.png",width:395pt,alt:"湖北经济学院法商学院"))
    v(14pt)
    align(center,text(font:zh-sans,size:34pt,[本科毕业论文（设计）]))
    v(19pt)
    align(center,text(font:zh-sans,size:34pt,[开题报告书]))
    v(53pt)
    align(center,block(width:316pt,{
      set text(size:15pt,weight:"bold")
      for (k,vv) in (("题　　目",meta.title),("系　　部","文法系"),("年　　级",g("cohort")),
        ("专　　业",g("major")),("班　　级",p("class_name")),("学　　号",p("student_code")),
        ("姓　　名",names.join("、")),("指导教师",p("advisor")),("职　　称",p("advisor_title")),("开题时间",g("proposal_date"))) {
        field(k,vv)
        v(7pt)
      }
    }))
  }
  next()
  form({
    sect([一、本选题研究的目的及意义])
    s("proposal-aim")
    if "proposal-aim" not in slots {v(235pt)}
    sect([二、本选题国内外研究状况综述])
    s("proposal-background")
    if "proposal-background" not in slots {v(190pt)}
  })
  next()
  form({
    sect([三、本选题研究的主要内容及写作提纲])
    {
      set heading(numbering:(..n)=>{
        let a=n.pos()
        if a.len()==1 {numbering("一、",a.last())}
        else if a.len()==2 {numbering("（一）",a.last())}
        else if a.len()==3 {numbering("1、",a.last())} else {numbering("（1）",a.last())}
      })
      slots.body
    }
    if slots.bibliography not in (none,[],[ ]) {
      sect([四、主要参考文献])
      let entries=slots.bib_entries
      let grouped=entries.filter(e=>e.lang!="zh")+entries.filter(e=>e.lang=="zh")
      let numbered=grouped.enumerate().map(((i,e))=>e+ (label: [\[#(i + 1)\]]))
      {set par(first-line-indent:0pt,leading:9pt,spacing:9pt);slots.at("bib_manual", default: none)}
      if numbered.len()>0{oni-bib-default(entries:numbered,leading:9pt,entry-spacing:9pt)}
    }
  })
  next()
  form({
    sect([五、完成措施及进度安排])
    s("proposal-schedule")
    if "appendix" in slots { slots.appendix }
    if named {
      sect([六、指导教师意见])
      s("advisor-opinion")
      v(16pt)
      block(breakable:false,align(right,[签　名：　　　　　#linebreak()年　　月　　日]))
      sect([七、系（部）审核意见])
      [1、通过　　2、完善后通过　　3、不通过]
      s("department-opinion")
      v(14pt)
      block(breakable:false,align(right,[系（部）公章#linebreak()年　　月　　日]))
    }
  })
}
