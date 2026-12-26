#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let signed=not meta.is_blind
  let names=if signed {meta.authors.map(a=>a.name)} else {()}
  let get(k)=meta.at(k,default:"")
  let priv(k)=if signed {get(k)} else {""}
  let skip()=pagebreak(weak:true)
  let face=latin-serif+zh-serif
  let m=(x:30mm,top:30mm,bottom:23mm)
  let centered(t,z:16pt,f:face)=align(center,text(font:f,size:z,weight:"bold",t))
  let field(k,v)=grid(columns:(104pt,1fr),align:left+bottom,[#k],block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),[#v]))
  let numbered(fmt,how)=context align(how,text(font:latin-serif,size:10.5pt,numbering(fmt,counter(page).get().first())))
  let band=align(center,{text(font:face,lang:"zh",size:9pt,[河南师范大学本科毕业论文]);v(3pt);line(length:100%,stroke:.5pt)})
  let section(t,face:face,listed:true)={
    show heading:set align(center)
    show heading:set text(font:face,size:16pt,weight:"bold")
    heading(level:1,numbering:none,outlined:listed,t)
  }
  let labelbox(t)=block(width:140pt,stroke:.5pt,align(center,t),inset:(x:7pt,y:10pt))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:71pt,top:65pt,bottom:53pt),numbering:none,header-ascent:10mm,footer-descent:4mm)
  set text(font:face,size:12pt,lang:"ru",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8.7pt,spacing:8.7pt,first-line-indent:(amount:1em,all:true))
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:face,weight:"bold",size:12pt)
  show heading:set block(above:12pt,below:12pt)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:14pt)
  let chapnum=(..n)=>{
    let a=n.pos()
    if a.len()==1 {[Глава #numbering("I",a.first())]} else {numbering("1.1",..a)}
  }
  let fig-num(n)={
    let ch=counter(heading).get().at(0,default:0)
    if ch>0 {numbering("1.1",ch,n)} else {numbering("1",n)}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Таблица],numbering:fig-num)
  show figure.where(kind:image):set figure(supplement:[Рисунок],numbering:fig-num)
  show figure.caption:set text(font:face,size:10.5pt,weight:"bold",lang:"ru")
  show figure.caption:set par(leading:3pt,spacing:3pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(justify:true,leading:3pt,spacing:3pt,hanging-indent:1em,first-line-indent:0pt)
  {
    set text(font:zh-sans,size:15pt,lang:"zh")
    set par(first-line-indent:0pt,justify:false)
    v(53pt)
    pad(left:44pt,grid(columns:(140pt,1fr),gutter:5pt,align:left+top,labelbox([河南师范大学#linebreak()本科毕业论文]),
      pad(top:8pt,underline(priv("student_code")))))
    v(88pt)
    centered(if get("title_zh")=="" {meta.title} else {get("title_zh")},z:20pt)
    v(11pt)
    v(1fr)
    align(center,block(width:308pt,{
      for (k,val) in (([学院名称：],[外国语学院]),([专业名称：],[俄语（师范）]),([年级班别：],get("grade")),([姓　　名：],names.join("、")),([指导教师：],priv("advisor"))) {
        field(k,val);v(9pt)
      }
    }))
    v(55pt);if get("date")!="" {align(center,[#get("date")])};v(86pt)
  }
  skip()
  {
    set par(first-line-indent:0pt,justify:false)
    set text(font:face,size:16pt,lang:"ru")
    v(66pt)
    centered(meta.title,z:18pt)
    v(73pt)
    align(center,stack(dir:ttb,spacing:17pt,[Хэнаньский педагогический университет],
      [Выпускная квалификационная работа на соискание],[степени бакалавра]))
    v(97pt)
    if signed {
      let author=if priv("author_ru")=="" {names.join(", ")} else {priv("author_ru")}
      align(center,stack(dir:ttb,spacing:13pt,[Выполнил(а):],emph(author),[Научный руководитель: #get("advisor_ru")]))
    }
    if get("date_ru")!="" {v(1fr);align(center,[#get("date_ru")]);v(32pt)}
  }
  if signed {
    skip()
    set text(lang:"zh")
    set par(first-line-indent:(amount:2em,all:true))
    centered([声　明],f:zh-sans)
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
  set page(margin:m,numbering:"I",header:band,footer:numbered("I",center))
  counter(page).update(1)
  if "abstract-zh" in slots {
    {
      set text(lang:"zh")
      set par(first-line-indent:(amount:2em,all:true))
      section([摘　要],face:zh-sans)
      slots.at("abstract-zh")
      if get("keywords_zh")!="" {v(14pt);text(font:zh-sans,weight:"bold",[关键词：])+get("keywords_zh")}
    }
    skip()
  }
  if "abstract" in slots or "abstract-en" in slots {
    section([Автореферат])
    slots.at("abstract",default:[])
    slots.at("abstract-en",default:[])
    if meta.keywords_list.len()>0 {v(14pt);[#strong[Ключевые слова:] #meta.keywords_list.join("; ")]}
    skip()
  }
  section([Оглавление],listed:false)
  {
    set par(first-line-indent:0pt,justify:false)
    show outline.entry.where(level:1):set text(weight:"bold")
    outline(title:none,depth:3,indent:1em)
  }
  skip()
  set page(numbering:"1",footer:pad(right:4pt,numbered("1",center)))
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
        v(10pt)
      }
      intro-content
    }else{section([Введение]);v(10pt);intro-content}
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
  if "conclusion" in slots {let section-content=slots.conclusion
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      skip();
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:true);show heading:set align(center);show heading:set text(font:face,size:16pt,weight:"bold");it}}else{it}
      }
    } else { skip();section([Заключение]);slots.conclusion }}
  if slots.bibliography not in (none,[]) {
    skip()
    section([Список литературы])
    set text(size:10.5pt)
    {set par(first-line-indent:0pt,leading:7pt,spacing:7pt);slots.at("bib_manual",default:none)}
    let es=slots.bib_entries
    let sort-key=e=>e.at("order",default:e.index)
    let by-language=es.filter(e=>e.lang!="zh").sorted(key:sort-key)+es.filter(e=>e.lang=="zh").sorted(key:sort-key)
    oni-bib-default(entries:if es.any(e=>e.label!=none){es}else{by-language.enumerate().map(((i,e))=>e+(label:[\[#(i+1)\]]))},leading:7pt,entry-spacing:7pt)
  }
  if signed and "acknowledgements" in slots {skip();section([Благодарность]);slots.acknowledgements}
  if "appendix" in slots {skip();section([Приложение]);slots.appendix}
  if signed and "publications" in slots {skip();section([大学本科期间发表的学术成果]);slots.publications}
}
