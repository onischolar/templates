#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let get(k)=meta.at(k,default:"")
  let pr(k)=if named {get(k)} else {""}
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let design=get("form")=="design"
  let eng=get("form")=="english"
  let song=zh-serif+latin-serif
  let hei=zh-sans+latin-serif
  let latin=latin-serif+zh-serif
  let next()=pagebreak(weak:true)
  let hdr=[湖南工商大学毕业论文（设计）]
  let footer(f)=context align(center,text(font:song,size:9pt,numbering(f,counter(page).get().first())))
  let t(h,size:14pt,face:hei)=align(center,text(font:face,size:size,weight:"bold",h))
  let sgn=[作者签名：　　　　　　　日期：　　　年　　月　　日]
  let circ(n)=if n < 21 {str.from-unicode(9311+n)} else {numbering("（1）",n)}
  let paren(n)=if n < 21 {str.from-unicode(9331+n)} else {numbering("（1）",n)}
  let labelnum(..n)={
    let a=n.pos()
    let last=a.last()
    if a.len()==4 { paren(last) }
    else if a.len()>=5 {circ(last)}
    else if design or eng { if a.len()==1 {numbering("1.",last)} else {numbering("1.1",..a)} }
    else if a.len()==1 {numbering("一、",last)}
    else if a.len()==2 {numbering("（一）",last)}
    else {numbering("1.",last)}
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:30mm,right:20mm,top:30mm,bottom:25mm),header:none,footer:none,header-ascent:11mm,footer-descent:11mm)
  set text(font:song,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:10pt,spacing:10pt,first-line-indent:(amount:2em,all:true),justify:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(font:if eng {latin} else {song},size:12pt)
  show heading:set block(above:10pt,below:10pt)
  show heading.where(level:1):set text(font:if eng {latin} else {hei},size:14pt,weight:"bold")
  show heading.where(level:2):set text(size:if eng {14pt} else {12pt},weight:"bold")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set text(font:song,size:10.5pt,weight:"bold")
  show figure.where(kind:table):set text(size:10.5pt)
  set math.equation(numbering:"（1）")
  set footnote(numbering:circ)
  show footnote.entry:set text(font:song,size:9pt)
  {
    set par(first-line-indent:0pt)
    block(inset:(left:5pt),image("wordmark.png",width:260.45pt,height:56.3pt,alt:"湖南工商大学"))
    v(85pt)
    t([毕业论文（设计）],size:50.5pt)
    v(85pt)
    set text(font:song,size:16pt)
    let field(k,val)=grid(columns:(80pt,1fr),align:(left+bottom,left+bottom),text(weight:"bold",k),
      block(width:100%,stroke:(bottom:(thickness:.55pt,dash:"dashed")),inset:(bottom:2pt),[#val]))
    align(center,block(width:305pt,{
    for (k,val) in (("题　目",meta.title),("学生姓名",names.join("、")),("学　号",pr("student_code")),
      ("学　院",get("school")),("专业班级",pr("major_class")),("指导教师",pr("advisor")),("职　称",pr("advisor_title"))) {
      field(k,val);v(7pt)
    }
    }))
    v(9pt)
    align(center,if get("submit_date")=="" {[　　　年　　月]} else {get("submit_date")})
  }
  if named {
    next()
    set text(size:14pt)
    set par(leading:16pt,spacing:16pt)
    t([湖南工商大学本科毕业论文（设计）诚信声明],size:22pt)
    v(24pt)
    if "declaration" in slots {slots.declaration}
    else {
      [本人郑重声明：所呈交的本科毕业论文（设计）是本人在指导老师的指导下，独立进行研究工作所取得的成果，成果不存在知识产权争议，除文中已经注明引用的内容外，本论文（设计）不含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究作出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
      v(28pt)
      align(left,pad(left:31.5pt,sgn))
    }
    next()
    t([湖南工商大学本科毕业论文（设计）#linebreak()版权使用授权书],size:22pt)
    v(24pt)
    if "authorization" in slots {slots.authorization}
    else {
      [本毕业论文（设计）《#meta.title》是本人在校期间所完成学业的组成部分，是在学校教师的指导下完成的。因此，本人特授权学校可将本毕业论文（设计）的全部或部分内容编入有关书籍、数据库保存，可采用复制、印刷、网页制作等方式将论文（设计）文本和经过编辑、批注等处理的论文（设计）文本提供给读者查阅、参考，可向有关学术部门和国家有关教育主管部门呈送复印件和电子文档。本毕业论文（设计）无论做何种处理，必须尊重本人的著作权，署明本人姓名。]
      v(28pt)
      align(left,pad(left:27pt,[论文（设计）作者（签字）　　　　　时间　　　年　　月　　日#linebreak()指导教师已阅（签字）　　　　　　　时间　　　年　　月　　日]))
    }
  }
  if "abstract" in slots or "abstract-en" in slots {
    next()
    {
      set page(numbering:"I",footer:footer("I"))
      counter(page).update(1)
      let abstract(is-eng)={
        let key=if is-eng {"abstract-en"} else {"abstract"}
        if key in slots {
          let terms=if is-eng {meta.keywords_en_list} else {meta.keywords_list}
          if is-eng {
            set text(font:latin)
            set par(first-line-indent:(amount:2em,all:true))
            t([ABSTRACT],face:latin)
            v(22pt)
            slots.at(key)
          } else {
            t([内容摘要]);v(22pt);slots.at(key)
          }
          if terms.len()>0 {
            v(22pt)
            t(if is-eng {[KEY WORDS]} else {[关键词]},face:if is-eng {latin} else {hei})
            v(22pt)
            set par(first-line-indent:0pt)
            terms.join(if is-eng {"; "} else {"；"})
          }
          next()
        }
      }
      if eng {abstract(true);abstract(false)} else {abstract(false);abstract(true)}
    }
  }
  set page(numbering:"I",footer:footer("I"))
  counter(page).update(1)
  t([目　　录],size:16pt)
  v(20pt)
  {
    set par(first-line-indent:0pt)
    show outline.entry.where(level:1):set text(font:hei,size:14pt,weight:"bold")
    show outline.entry.where(level:2):set text(font:song,size:12pt,weight:"bold")
    outline(title:none,depth:3,indent:1.5em)
  }
  next()
  set page(numbering:"1",
    header:align(center,text(font:song,size:9pt,hdr)),
    footer:context align(center,text(font:song,size:9pt,[第 #counter(page).display() 页 共 #counter(page).final().first() 页])))
  counter(page).update(1)
  t(meta.title,size:16pt,face:if eng {latin} else {hei})
  v(22pt)
  {
    set text(font:if eng {latin} else {song})
    set heading(numbering:labelnum)
    slots.body
  }
  if slots.bibliography!=none {
    next()
    heading(numbering:none)[参考文献]
    render-bib(slots.bibliography)
  }
  if "notation" in slots {
    next()
    heading(numbering:none)[符号说明]
    slots.notation
  }
  if "appendix" in slots {
    next()
    heading(numbering:none)[附录]
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    {
      show figure.where(kind:table):set figure(numbering:n=>"A-"+str(n))
      show figure.where(kind:image):set figure(numbering:n=>"A-"+str(n))
      set math.equation(numbering:n=>"（A-"+str(n)+"）")
      set heading(outlined:false)
      slots.appendix
    }
  }
  if named and "acknowledgements" in slots {
    next()
    heading(numbering:none)[致谢]
    slots.acknowledgements
  }
}
