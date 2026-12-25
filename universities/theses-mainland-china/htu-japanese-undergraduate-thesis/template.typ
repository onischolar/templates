#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show regex("[\\p{Latin}\\p{Nd}][\\p{Latin}\\p{Nd}\\p{M}]*"): set text(font:latin-serif)
  show:oni-academic-defaults
  let signed=not meta.is_blind
  let names=if signed {meta.authors.map(a=>a.name)} else {()}
  let get(k)=meta.at(k,default:"")
  let priv(k)=if signed {get(k)} else {""}
  let skip()=pagebreak(weak:true)
  let face=("MS Mincho",)+zh-serif+latin-serif
  // Fixed Chinese front matter retains the Chinese faces in the shared stack.
  let cn-face=(zh-serif+latin-serif).filter(f=>f not in cjk-faces.ja.serif)
  let cn-sans=zh-sans.filter(f=>f not in cjk-faces.ja.sans)
  let m=(x:90pt,top:96pt,bottom:53pt)
  let centered(t,z:16pt,f:face)=align(center,text(font:f,size:z,weight:"bold",t))
  let field(k,v)=grid(columns:(104pt,1fr),align:left+bottom,[#k],block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),align(center,[#v])))
  let numbered(fmt,how)=context align(how,text(font:latin-serif,size:10.5pt,numbering(fmt,counter(page).get().first())))
  let band=align(center,{text(font:cn-face,lang:"zh",size:9pt,[河南师范大学本科毕业论文]);v(3pt);line(length:100%,stroke:.5pt)})
  let section(t,face:face,listed:true)={
    show heading:set align(center)
    show heading:set text(font:face,size:16pt,weight:"bold")
    heading(level:1,numbering:none,outlined:listed,t)
  }
  let labelbox(t)=block(width:140pt,stroke:.5pt,align(center,t),inset:(x:7pt,y:10pt))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:71pt,top:65pt,bottom:53pt),numbering:none,header-ascent:10mm,footer-descent:4mm)
  set text(font:face,size:12pt,lang:"ja",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8.7pt,spacing:8.7pt,first-line-indent:(amount:1em,all:true))
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:face,weight:"bold",size:12pt)
  show heading:set block(above:12pt,below:12pt)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(center)
  let chapnum=(..n)=>{
    let a=n.pos()
    if a.len()==1 {numbering("第1章",a.first())} else {numbering("1.1",..a)}
  }
  let fig-num(n)={
    let ch=counter(heading).get().at(0,default:0)
    if ch>0 {numbering("1.1",ch,n)} else {numbering("1",n)}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表],numbering:fig-num)
  show figure.where(kind:image):set figure(supplement:[图],numbering:fig-num)
  show figure.caption:set text(font:zh-sans,size:10.5pt,lang:"zh")
  {
    set text(font:cn-sans,size:15pt,lang:"zh")
    set par(first-line-indent:0pt,justify:false)
    grid(columns:(140pt,1fr),gutter:54pt,align:left+horizon,labelbox([河南师范大学#linebreak()本科毕业论文]),
      [学号：#priv("student_code")])
    v(121pt)
    centered(if get("title_zh")=="" {meta.title} else {get("title_zh")},z:20pt,f:cn-face)
    v(1fr)
    align(center,block(width:348pt,{
      for (k,val) in (([学院名称：],[外国语学院]),([专业名称：],[日语]),([年级班别：],get("grade")),([姓　　名：],names.join("、")),([指导教师：],priv("advisor"))) {
        field(k,val);v(22pt)
      }
    }))
    if get("date")!="" {v(3pt);align(center,[#get("date")])};v(30pt)
  }
  if signed {
    skip()
    set text(font:cn-face,lang:"zh")
    set par(first-line-indent:(amount:2em,all:true))
    centered([声　明],f:cn-sans)
    v(67pt)
    if "declaration" in slots {slots.declaration} else {
      [本论文所含内容是在指导教师的指导下，由学生本人通过科学的研究方法获得的。论文所使用数据等无抄袭他人成果情况，学生本人对论文的内容和方法的真实性负全部责任。

      论文经导师审核，同意参加学院组织的本科生毕业论文答辩，并按照答辩意见对论文进行了修改和完善。

      本论文撰写格式符合相关规定，现经导师同意提交学校。论文所提交电子版和打印版一致。]
      v(91pt)
      grid(columns:(1fr,1fr),[学生签名：],[指导教师签名：])
      v(54pt)
      grid(columns:(1fr,1fr),[　年　月　日],[　年　月　日])
    }
  }
  skip()
  {
    set text(size:15pt)
    set par(first-line-indent:0pt,justify:false)
    v(21pt)
    pad(left:31pt,grid(columns:(140pt,1fr),gutter:13pt,align:left+horizon,labelbox([河南師範大学#linebreak()卒業論文]),
      [学籍番号：#priv("student_code")]))
    v(97pt)
    centered(meta.title,z:20pt)
    v(1fr)
    align(center,block(width:330pt,{
      let author=if priv("author_ja")=="" {names.join("、")} else {priv("author_ja")}
      for (k,val) in (([学院学部：],[外国語学院]),([専　　攻：],get("major_ja")),([年　　級：],get("grade_ja")),([氏　　名：],author),([指導教官：],priv("advisor_ja"))) {
        field(k,val);v(20pt)
      }
    }))
    if get("date")!="" {v(13pt);align(center,[#get("date")])};v(30pt)
  }
  skip()
  set page(margin:m,numbering:"I",header:band,footer:numbered("I",center))
  counter(page).update(1)
  if "abstract-zh" in slots {
    {
      set text(font:cn-face,lang:"zh")
      set par(first-line-indent:(amount:2em,all:true))
      section([摘　要],face:cn-sans,listed:false)
      slots.at("abstract-zh")
      if get("keywords_zh")!="" {v(14pt);text(font:cn-sans,weight:"bold",[关键词：])+get("keywords_zh")}
    }
    skip()
  }
  if "abstract" in slots or "abstract-en" in slots {
    section([要　旨])
    slots.at("abstract",default:[])
    slots.at("abstract-en",default:[])
    if meta.keywords_list.len()>0 {v(14pt);[キーワード：#meta.keywords_list.join("、")]}
    skip()
  }
  section([目　次],listed:false)
  {
    set par(first-line-indent:0pt,justify:false)
    outline(title:none,depth:2,indent:1em)
  }
  skip()
  set page(numbering:"1",footer:pad(right:4pt,numbered("1",right)))
  counter(page).update(1)
  if "introduction" in slots {
    let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if intro-titled {
      set heading(numbering:none)
      show heading.where(level:1):it=>{
        set align(center)
        set text(font:face,size:16pt,weight:"bold")
        it
      }
      intro-content
    }else{section([はじめに]);intro-content}
    skip()
  }
  {
    counter(heading).update(0)
    set heading(numbering:chapnum)
    show heading.where(level:1):it=>{
      if counter(heading).at(it.location()).first()>1 {skip()}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      it
    }
    slots.body
  }
  if "conclusion" in slots {skip();section([おわりに]);slots.conclusion}
  if slots.bibliography!=none {skip();section([参考文献]);render-bib(slots.bibliography)}
  if signed and "acknowledgements" in slots {skip();section([謝　辞]);slots.acknowledgements}
  if "appendix" in slots {skip();section([付録]);slots.appendix}
}
