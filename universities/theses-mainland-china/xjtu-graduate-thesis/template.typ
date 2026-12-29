#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let body=slots.body
  let children=body.at("children",default:(body,)).filter(x=>x!=none)
  let has-headings=children.any(x=>x.func()==heading)
  let doctor=g("degree") in ("academic-doctor","professional-doctor")
  let professional=g("degree") in ("professional-master","professional-doctor")
  let zh-degree=if doctor{"博士"}else{"硕士"}
  let en-degree=if doctor{"Dissertation"}else{"Thesis"}
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let candidate=names.first(default:"")
  let sheet=(paper:"a4",margin:(top:30mm,bottom:25mm,x:26mm))
  let next()=pagebreak(weak:true)
  let leaf(body)=page(..sheet,header:none,footer:none,numbering:none,body)
  let recto()={
    if g("duplex")==true{
      [#metadata(none)<xjtu-before-blank>]
      pagebreak(to:"odd",weak:true)
      [#metadata(none)<xjtu-after-blank>]
    }else{next()}
  }
  let blank(p)=g("duplex")==true and query(<xjtu-before-blank>).any(e=>e.location().page()==p - 1) and query(<xjtu-after-blank>).any(e=>e.location().page()==p + 1)
  let c(body,size:16pt,font:zh-serif,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    text(body,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let rows(content,label-width:42mm)=align(center,block(width:138mm,grid(columns:(label-width,1fr),row-gutter:12pt,column-gutter:3mm,align:(right+top,left+top),..content.map(((a,b))=>(a,b)).flatten())))
  let zh-rows=(
    ([学位申请人：],candidate),
    ([指导教师：],g("supervisor")),
    ([合作导师：],g("co_supervisor")),
    (if professional{[类别（领域）：]}else{[学科名称：]},g("major")),
    (if professional{[学位类型：]}else{[学科门类：]},if professional{"专业学位"}else{g("discipline")}),
    ([论文提交日期：],g("date"))
  )
  let en-rows=(
    ([Candidate:],if g("author_en")!=""{g("author_en")}else{candidate}),
    ([Supervisor:],g("supervisor_en")),
    ([Co-supervisor:],g("co_supervisor_en")),
    ([Discipline / Field:],g("major_en")),
    ([Date of submission:],g("date_en"))
  )
  let continued=(page,last)=>if page>0{context{
    let f=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if f!=none{
      align(center,block(width:100%,{
        set par(first-line-indent:0pt,justify:false,leading:4pt)
        text([#f.supplement #numbering(f.numbering,..f.counter.at(f.location()))（续）],font:zh-serif,size:10.5pt)
        v(6pt)
      }))
    }
  }}
  show:oni-academic-defaults.with(continued:continued)
  let full-width-table(it)={
    let (children,columns,..options)=it.fields()
    table(columns:(1fr,)*columns.len(),..options,..children)
  }
  let full-width-body(content)={
    if content.func()==table{return full-width-table(content)}
    for item in content.at("children",default:(content,)){
      if item.func()==table{full-width-table(item)}else{item}
    }
  }
  show:oni-figures.with(layout:p=>{
    let b=if p.kind==table{full-width-body(p.body)}else{p.body}
    if p.above{p.words;p.captions;b}else{b;p.captions}
    if p.note!=none{block(above:.35em,align(left,text(size:.85em,p.note)))}
    p.footnotes
  })
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
  set document(title:meta.title,author:names)
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  leaf({
    set text(font:zh-serif,size:14pt)
    set par(first-line-indent:0pt,justify:false)
    grid(columns:(1fr,1fr),align:(left+top,right+top),
      [分类号：#g("clc")],[密级：#g("classification")],
      if meta.is_blind{[]}else{[学号：#g("student_id")]},[])
    v(22mm)
    c("西安交通大学"+zh-degree+"学位论文",size:22pt,bold:true)
    v(22mm)
    c(meta.title,size:22pt,bold:true)
    v(1fr)
    if not meta.is_blind{rows(zh-rows.filter(((a,b))=>b!=""))}
    v(18mm)
  })
  if candidate!="" or g("title_en")!="" or has-headings{
    leaf({
      v(14mm)
      c(meta.title,size:22pt,bold:true)
      v(14mm)
      c("西安交通大学"+zh-degree+"学位论文",size:16pt)
      v(25mm)
      if not meta.is_blind{set text(size:16pt);rows(zh-rows.filter(((a,b))=>b!=""))}
    })
    leaf({
      set text(font:latin-serif,size:16pt)
      v(14mm)
      c(g("title_en"),size:22pt,font:latin-serif,bold:true)
      v(14mm)
      c(en-degree+" of Xi’an Jiaotong University",size:16pt,font:latin-serif)
      v(25mm)
      if not meta.is_blind{rows(en-rows.filter(((a,b))=>b!=""),label-width:55mm)}
    })
  }
  if candidate!="" or has("committee"){
    recto()
    leaf({
      c(zh-degree+"学位论文答辩委员会",size:16pt,bold:true)
      v(20pt)
      c(meta.title,size:16pt,bold:true)
      v(30mm)
      set text(size:16pt)
      set par(first-line-indent:0pt,leading:7pt,spacing:10pt,justify:false)
      if not meta.is_blind{
        [答辩人：#candidate]
        parbreak()
        [答辩委员会委员：]
        if has("committee"){s("committee")}
        v(16pt)
        if g("committee_date")!=""{[答辩时间：#g("committee_date")];parbreak()}
        if g("committee_place")!=""{[答辩地点：#g("committee_place")]}
      }
    })
  }
  let shown-name(h)=if h.numbering==none{h.body}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.5em)#h.body]}
  let running=context{
    let p=here().page()
    if blank(p){return}
    let starts=query(<xjtu-number-start>).filter(e=>e.location().page()<=p)
    let n=if starts.len()>0{p - starts.last().location().page() + 1}else{counter(page).get().first()}
    let chapters=query(heading.where(level:1)).filter(e=>e.location().page()<=p)
    let title=if calc.even(n){"西安交通大学"+zh-degree+"学位论文"}else if chapters.len()>0{shown-name(chapters.last())}else{[]}
    block(width:100%,{
      set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
      align(center,text(title,size:10.5pt,font:zh-serif))
      v(2pt)
      line(length:100%,stroke:.5pt)
      v(1.5pt)
      line(length:100%,stroke:.5pt)
    })
  }
  let folio=fmt=>context{
    let p=here().page()
    if not blank(p){
      let starts=query(<xjtu-number-start>).filter(e=>e.location().page()<=p)
      let n=if starts.len()>0{p - starts.last().location().page() + 1}else{counter(page).get().first()}
      align(if calc.odd(n){right}else{left},text(counter(page).display(fmt),size:10.5pt,font:latin-serif))
    }
  }
  let thesis-types=(
    theory:("理论研究","Theoretical Research"),
    fundamentals:("应用基础","Application Fundamentals"),
    applied:("应用研究","Application Research"),
    research:("研究报告","Research Report"),
    design:("设计报告","Design Report"),
    case:("案例分析","Case Study"),
    investigation:("调研报告","Investigation Report"),
    development:("产品研发","Product Development"),
    engineering:("工程设计","Engineering Design"),
    management:("工程/项目管理","Engineering/Project Management"),
    other:("其它","Others")
  )
  let tt=thesis-types.at(g("paper_type"),default:("",""))
  if has("abstract") or has("abstract-en") or has-headings{
    if g("duplex")==true{pagebreak(to:"odd",weak:true)}
    set page(..sheet,header:running,header-ascent:10mm,footer:folio("I"),footer-descent:7.5mm,numbering:"I")
    counter(page).update(1)
    [#metadata(none)<xjtu-number-start>]
    show heading.where(numbering:none):set text(font:zh-serif,size:16pt)
    show heading.where(numbering:none):it=>block(width:100%,above:12pt,below:12pt,sticky:true,align(center,it))
    if has("abstract"){
      heading([摘　要],numbering:none,outlined:true)
      if g("funding")!="" and not meta.is_blind{
        footnote(numbering:_=>[],g("funding"))
      }
      s("abstract")
      if meta.keywords_list.len()>0{
        v(6pt)
        set par(first-line-indent:0pt)
        [#strong[关 键 词：]#meta.keywords_list.join("；")]
      }
      if tt.first()!=""{parbreak();set par(first-line-indent:0pt);[#strong[论文类型：]#tt.first()]}
      if has("abstract-en") or not has-headings{next()}
    }
    if has("abstract-en"){
      show heading.where(numbering:none):set text(font:latin-serif,size:16pt)
      heading([ABSTRACT],numbering:none,outlined:true)
      set text(font:latin-serif,size:12pt,lang:"en")
      set par(first-line-indent:0pt,leading:4.5pt,spacing:16.5pt)
      if g("funding_en")!="" and not meta.is_blind{footnote(numbering:_=>[],g("funding_en"))}
      s("abstract-en")
      if meta.keywords_en_list.len()>0{v(6pt);[#strong[KEY WORDS: ]#meta.keywords_en_list.join("; ")]}
      if tt.last()!=""{parbreak();[#strong[TYPE OF #upper(en-degree): ]#tt.last()]}
      if not has-headings{next()}
    }
    if has-headings{
      recto()
      heading([目　录],numbering:none,outlined:false)
      show outline.entry:set text(font:zh-serif,size:12pt)
      show outline.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
      show outline.entry: it=>if it.element.body==[声明]{link(it.element.location(),it.element.body)}else{it}
      outline(title:none,depth:3,indent:1em)
      next()
      heading([CONTENTS],numbering:none,outlined:false)
      context{
        let english=if has("toc-en"){
          s("toc-en").at("children",default:(s("toc-en"),)).filter(x=>x.func()==heading)
        }else{()}
        let heads=query(heading.where(outlined:true)).filter(x=>x.level<=3)
        let numbered=heads.filter(x=>x.numbering!=none)
        let compatible=numbered.len()==english.len() and numbered.enumerate().all(((i,h))=>h.level==english.at(i).at("depth",default:1))
        let standards=(
          ([摘　要],[ABSTRACT (Chinese)]),([ABSTRACT],[ABSTRACT (English)]),([主要符号表],[List of Symbols]),
          ([致　谢],[Acknowledgements]),([参考文献],[References]),
          ([攻读学位期间取得的研究成果],[Achievements]),([答辩委员会会议决议],[Decision of Defense Committee]),
          ([常规评阅人名单],[General Reviewers List]),([声明],[Declarations])
        )
        let body-start=query(<xjtu-number-start>).last(default:none)
        let appendix-start=query(<xjtu-appendix-start>).first(default:none)
        set text(font:latin-serif,size:12pt)
        set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
        if has("toc-en") and not compatible{block(width:100%,above:3pt,below:6pt,text(size:10.5pt,font:if meta.lang.starts-with("zh"){zh-serif}else{latin-serif},if meta.lang.starts-with("zh"){[译目录标题须与相应正文标题的数量及层级一致；未匹配项暂显示正文标题。]}else{[Translated contents headings must match the number and levels of the source headings. Unmatched titles are shown in their original language.]}))}
        for h in heads{
          let standard=standards.find(x=>x.first()==h.body)
          let text-body=if standard!=none{standard.last()}else if compatible and h.numbering!=none{
            english.at(numbered.position(x=>x.location()==h.location())).body
          }else{h.body}
          let label=if h.numbering==none{[]}else if h.level==1 and appendix-start!=none and h.location().page()>=appendix-start.location().page(){[Appendix #numbering("A",counter(heading).at(h.location()).first())#box(width:.5em)]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.5em)]}
          let n=counter(page).at(h.location()).first()
          let page-number=if h.body==[声明]{[]}else if body-start!=none and h.location().page() < body-start.location().page(){numbering("I",n)}else{str(n)}
          block(width:100%,above:1pt,below:1pt,pad(left:(h.level - 1)*1em,link(h.location(),[#label#text-body#box(width:1fr,repeat[.])#page-number])))
        }
      }
      if has("symbols"){next()}
    }
    if has("symbols"){
      heading([主要符号表],numbering:none,outlined:true)
      pad(left:1em,s("symbols"))
      if not has-headings{next()}
    }
  }
  if has-headings{recto()}
  set page(..sheet,header:running,header-ascent:10mm,footer:folio("1"),footer-descent:7.5mm,numbering:"1")
  counter(page).update(1)
  counter(footnote).update(0)
  if has-headings{[#metadata(none)<xjtu-number-start>]}
  set heading(numbering:"1.1")
  show heading.where(level:1):it=>{
    if it.numbering!=none{next()}
    set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:0pt)
    block(width:100%,above:24pt,below:12pt,sticky:true,align(center,text(it,font:zh-serif,size:16pt,weight:"regular")))
  }
  show heading.where(level:2):it=>block(width:100%,above:16pt,below:8pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:0pt)
    text(it,font:zh-serif,size:15pt,weight:"regular")
  })
  show heading.where(level:3):it=>block(width:100%,above:8pt,below:0pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:0pt)
    pad(left:2em,text(it,font:zh-serif,size:14pt,weight:"regular"))
  })
  let num(n)=[#counter(heading).get().first()-#n]
  show figure.where(kind:image):set figure(supplement:[图],numbering:num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:num,gap:6pt)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:0pt)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:0pt)
  set table(inset:4pt,align:center+horizon,stroke:(_,y)=>if y==0{(top:1.5pt,bottom:1pt)})
  set math.equation(supplement:[式],numbering:n=>[(#num(n))],number-align:right)
  for x in children{
    if x.func()==heading and x.at("depth",default:1)==1{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    x
  }
  let end(t)={next();heading(t,numbering:none,outlined:true)}
  if not meta.is_blind and has("acknowledgements"){end([致　谢]);s("acknowledgements")}
  if has("bibliography"){end([参考文献]);render-bib(slots.bibliography,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)}
  if has("appendix"){
    next()
    [#metadata(none)<xjtu-appendix-start>]
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    let app-num(n)=[附录 #numbering("A-1",counter(heading).get().first(),n)]
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:n=>[(#app-num(n))])
    for x in s("appendix").at("children",default:(s("appendix"),)).filter(x=>x!=none){
      if x.func()==heading and x.at("depth",default:1)==1{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      x
    }
  }
  if not meta.is_blind and has("publications"){end([攻读学位期间取得的研究成果]);s("publications")}
  if meta.is_blind and has("blind-publications"){end([攻读学位期间取得的研究成果]);s("blind-publications")}
  if has-headings or has("defense-decision"){
    end([答辩委员会会议决议])
    if not meta.is_blind and has("defense-decision"){s("defense-decision")}
  }
  if has-headings or has("reviewers"){
    end([常规评阅人名单])
    if not meta.is_blind and has("reviewers"){s("reviewers")}
  }
  if not meta.is_blind and (candidate!="" or has("declaration") or has("authorization")){
    next()
    set page(..sheet,header:none,footer:none,numbering:none)
    show heading.where(numbering:none):it=>block(width:100%,above:0pt,below:8pt,sticky:true,align(center,it))
    heading([声明],numbering:none,outlined:true)
    set text(size:12pt)
    set par(first-line-indent:2em,leading:4.5pt,spacing:4.5pt)
    if has("declaration"){s("declaration")}
    else{
      [#strong[学位论文独创性声明（1）]]
      parbreak()
      [本人声明：所呈交的学位论文系在导师指导下本人独立完成的研究成果。文中依法引用他人的成果，均已做出明确标注或得到许可。论文内容未包含法律意义上已属于他人的任何形式的研究成果，也不包含本人已用于其他学位申请的论文或成果。]
      parbreak()
      [本人如违反上述声明，愿意承担以下责任和后果：]
      parbreak()
      [1．交回学校授予的学位证书；#linebreak()2．学校可在相关媒体上对作者本人的行为进行通报；#linebreak()3．本人按照学校规定的方式，对因不当取得学位给学校造成的名誉损害，进行公开道歉。#linebreak()4．本人负责因论文成果不实产生的法律纠纷。]
      parbreak()
      [论文作者（签名）：　　　　 日期：　　年　　月　　日]
      parbreak()
      [#strong[学位论文独创性声明（2）]]
      parbreak()
      [本人声明：研究生所提交的本篇学位论文已经本人审阅，确系在本人指导下由该生独立完成的研究成果。]
      parbreak()
      [本人如违反上述声明，愿意承担以下责任和后果：#linebreak()1．学校可在相关媒体上对本人的失察行为进行通报；#linebreak()2．本人按照学校规定的方式，对因失察给学校造成的名誉损害，进行公开道歉。#linebreak()3．本人接受学校按照有关规定做出的任何处理。]
      parbreak()
      [指导教师（签名）：　　　　 日期：　　年　　月　　日]
    }
    parbreak()
    [#strong[学位论文知识产权权属声明]]
    parbreak()
    if has("authorization"){s("authorization")}
    else{
      [我们声明，我们提交的学位论文及相关的职务作品，知识产权归属学校。学校享有以任何方式发表、复制、公开阅览、借阅以及申请专利等权利。学位论文作者离校后，或学位论文导师因故离校后，发表或使用学位论文或与该论文直接相关的学术论文或成果时，署名单位仍然为西安交通大学。]
    }
    parbreak()
    [论文作者（签名）：　　　　 日期：　　年　　月　　日#linebreak()指导教师（签名）：　　　　 日期：　　年　　月　　日]
    parbreak()
    text([(本声明的版权归西安交通大学所有，未经许可，任何单位及任何个人不得擅自使用)],size:10.5pt)
  }
}
