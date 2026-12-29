
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let signed=not meta.is_blind
  let names=if signed {meta.authors.map(a=>a.name)} else {()}
  let get(k)=meta.at(k,default:"")
  let next()=pagebreak(weak:true)
  let zh=zh-serif+latin-serif
  let en=latin-serif+zh-serif
  let centered(t,sz:16pt,face:zh-sans)=align(center,text(font:face,size:sz,weight:"bold",t))
  let cover-en-title=(if meta.at("title_en",default:"") not in (none,""){meta.title_en}else{meta.title})
  let foot(fmt)=context align(center,text(size:10.5pt,font:en,numbering(fmt,counter(page).get().first())))
  let unit=[河南师范大学本科毕业论文（翻译实践报告）]
  let hband=align(center,{text(size:9pt,font:zh,unit);v(3pt);line(length:100%,stroke:.5pt)})
  let margin=(left:30mm,right:20mm,top:20mm,bottom:20mm)
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:margin,numbering:none,header-ascent:4mm,footer-descent:6mm)
  set text(font:zh,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:true,first-line-indent:(amount:2em,all:true))
  show heading:set par(first-line-indent:0pt)
  show heading:set text(font:zh-sans,size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:12pt)
  show heading.where(level:1):set text(size:15pt)
  show heading.where(level:2):set text(size:14pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set text(size:10.5pt)
  {
    set par(first-line-indent:0pt)
    v(30pt)
    pad(left:25pt,grid(columns:(140pt,1fr),gutter:5pt,align:top,
      block(width:100%,stroke:.5pt,align(center,text(font:zh-sans,size:14pt,[河南师范大学#linebreak()本科毕业论文])),inset:(x:7pt,y:12pt)),
      pad(top:10pt,text(font:zh-sans,size:10.5pt,[#if signed {underline(get("student_code"))}]))))
    v(73pt)
    centered([《#meta.title》],sz:20pt,face:zh)
    if get("excerpt")!="" {v(12pt);centered([（#get("excerpt")）],sz:20pt,face:zh)}
    v(21pt)
    centered([翻译实践报告],sz:20pt,face:zh)
    v(130pt)
    set text(font:zh-sans+en,size:15pt)
    pad(left:38pt,{
      let field(k,value)=grid(columns:(92pt,1fr),align:left+top,[#k：],block(width:245pt,stroke:(bottom:.5pt),inset:(bottom:2pt),[#value]))
      field([学 院 名 称],[外 国 语 学 院])
      v(13pt); field([专 业 名 称],[翻　译])
      v(13pt); field([年 级 班 别],get("grade"))
      if signed {v(13pt);field([姓　　　名],names.join("、"));v(13pt);field([指 导 教 师],get("advisor"))}
    })
    if get("date")!="" {v(23pt);align(center,text(font:zh,[#get("date")]))}
  }
  next()
  {
    set par(first-line-indent:0pt)
    set text(font:en,size:16pt,lang:"en")
    v(36pt)
    centered([A Report on the Translation of],sz:18pt,face:en)
    v(25pt)
    centered(emph(cover-en-title),sz:18pt,face:en)
    if get("excerpt_en")!="" {v(17pt);centered([(#get("excerpt_en"))],sz:18pt,face:en)}
    v(64pt)
    align(center,stack(dir:ttb,spacing:19pt,[A Thesis Submitted],[to Faculty of International Studies of],
      [Henan Normal University],[in Partial Fulfillment of the Requirements],[for the Degree of Bachelor of Arts]))
    if signed {
      v(48pt)
      align(center,stack(dir:ttb,spacing:10pt,[By],if get("author_en")!="" {get("author_en")} else {names.join(", ")},
        [Supervisor: #get("advisor_en")]))
    }
    if get("date_en")!="" {v(23pt);align(center,[#get("date_en")])}
  }
  if signed {
    next()
    centered([声　明])
    v(65pt)
    if "declaration" in slots {slots.declaration} else {
      [本论文所含内容是在指导教师的指导下，由学生本人通过科学的研究方法获得的。论文所使用数据等无抄袭他人成果情况，学生本人对论文的内容和方法的真实性负全部责任。

      论文经导师审核，同意参加学院组织的本科生毕业论文答辩，并按照答辩意见对论文进行了修改和完善。

      本论文撰写格式符合相关规定，现经导师同意提交学校。论文所提交电子版和打印版一致。]
      v(86pt)
      grid(columns:(1fr,1fr),[学生签名：],[指导教师签名：])
      v(44pt)
      grid(columns:(1fr,1fr),[　年　月　日],[　年　月　日])
    }
  }
  next()
  let front-title(body,face:zh-sans)={
    show heading: set align(center)
    show heading: set text(font:face,size:16pt,weight:"bold")
    heading(numbering:none,level:1,body)
  }
  set page(numbering:"I",footer:foot("I"))
  counter(page).update(1)
  if "abstract" in slots {
    front-title([摘　要])
    slots.abstract
    if meta.keywords_list.len()>0 {v(12pt);strong[关键词：] + meta.keywords_list.join("；")}
    next()
  }
  if "abstract-en" in slots {
    set text(font:en,lang:"en")
    front-title([Abstract],face:en)
    slots.at("abstract-en")
    if meta.keywords_en_list.len()>0 {v(12pt);strong[Key Words: ] + meta.keywords_en_list.join("; ")}
    next()
  }
  front-title([目　录])
  {
    set par(first-line-indent:0pt)
    outline(title:none,depth:4,indent:(depth)=>if depth==1 {0em} else if depth==2 {2em} else if depth==3 {3.5em} else {4.5em})
  }
  next()
  set page(margin:margin,numbering:"1",header:hband,footer:foot("1"))
  counter(page).update(1)
  if "parallel-translation" in slots {
    front-title([原文与译文])
    show table:set table(stroke:.4pt,inset:(x:4pt,y:4pt),align:left+top)
    show table.where(columns:2): t=>{
      let f=t.fields()
      let cells=f.remove("children")
      f.columns=(1fr,.8fr)
      table(..f,..cells)
    }
    slots.at("parallel-translation")
    next()
  }
  front-title([翻译实践报告])
  {
    counter(heading).update(0)
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if a.len()==1 {numbering("1．",a.first())} else {numbering("1.1",..a)}
    })
    slots.body
  }
  if slots.bibliography not in (none,[]) {
    next()
    front-title([参考文献])
    {set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt);slots.at("bib_manual", default: none)}
    oni-bib-default(entries:slots.bib_entries.enumerate().map(((i,e))=>e+(label:[\[#(i+1)\]])),leading:8.7pt,entry-spacing:8.7pt)
  }
  if signed and "acknowledgements" in slots {
    next()
    set page(header:none)
    front-title([致　谢])
    slots.acknowledgements
  }
  if "appendix" in slots {
    next()
    set page(header:none)
    front-title([附录])
    slots.appendix
  }
  if signed and "publications" in slots {
    next()
    set page(header:none)
    front-title([大学本科期间发表的学术成果])
    slots.publications
  }
}
