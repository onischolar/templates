#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let english=meta.lang.starts-with("en")
  let d=g("degree")
  let phd=d.starts-with("doctor")
  let professional=d.ends-with("professional")
  let degree=if phd{"博士"}else{"硕士"}
  let zh-title=if english{g("title_zh")}else{meta.title}
  let en-title=if english{meta.title}else{g("title_en")}
  let paper=(paper:"a4",margin:30mm)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=seq(slots.body)
  let heads=body.any(x=>x!=none and x.func()==heading)
  let work=body.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let full=candidate!="" or work or has("abstract") or has("abstract-en")
  let centered(t,size:16pt,font:zh-serif,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text(t,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let continued=(page,last)=>if page>0{context{
    [#metadata(none)<sustech-table-cont>]
    let f=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if f!=none{
      centered([#(if english{"Continued " }else{"续"})#f.supplement #numbering(f.numbering,..f.counter.at(f.location())) #f.caption.body],size:11pt)
      v(5pt)
    }
  }}
  show:oni-academic-defaults.with(continued:continued)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(sticky:true,above:12pt,below:6pt,p.captions)
      p.body
    }else{
      p.body
      block(above:6pt,below:12pt,p.captions)
    }
    if p.note!=none{block(above:6pt,below:12pt,align(left,text(p.note,size:10.5pt)))}
    p.footnotes
  })
  set document(title:meta.title,author:if candidate==""{()}else{(candidate,)})
  set text(font:if english{latin-serif}else{zh-serif},size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8pt,spacing:8pt)
  let cover-title=if zh-title=="" and english{meta.title}else{zh-title}
  let degree-zh=if g("degree_name").ends-with(degree){g("degree_name")}else{g("degree_name")+degree}
  page(..paper,header:none,footer:none,numbering:none,{
    set text(font:zh-serif,size:18pt)
    set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:0pt)
    v(21mm)
    centered(degree+"学位论文",size:24pt,bold:true)
    v(20mm)
    centered(cover-title,size:22pt,font:zh-sans,bold:true)
    v(10pt)
    centered(upper(en-title),size:18pt,font:latin-serif,bold:true)
    v(1fr)
    if not meta.is_blind{
      grid(columns:(44mm,1fr),row-gutter:9pt,align:left+top,[研　究　生：],candidate,[指导教师：],g("supervisor"))
      if g("co_supervisor")!=""{grid(columns:(44mm,1fr),align:left+top,[副指导教师：],g("co_supervisor"))}
    }
    v(18mm)
    centered([南方科技大学],size:18pt)
    centered(g("date"),size:18pt)
    v(4mm)
  })
  if full{
    page(..paper,header:none,footer:none,numbering:none,{
      set text(font:zh-serif,size:12pt)
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
      grid(columns:(1fr,1fr),row-gutter:3pt,align:left+top,[中图分类号：#g("clc")],[学校代码：14325],[UDC：#g("udc")],[密级：#g("confidentiality")])
      v(24mm)
      centered(degree-zh+"学位论文",size:18pt,bold:true)
      v(15mm)
      centered(cover-title,size:22pt,font:zh-sans,bold:true)
      v(1fr)
      let row-title(t)=text(t,font:zh-sans,size:14pt)
      set text(size:14pt)
      grid(columns:(47mm,1fr),row-gutter:8pt,align:left+top,
        row-title([学位申请人：]),candidate,row-title([指导教师：]),if meta.is_blind{""}else{g("supervisor")},
        ..if not meta.is_blind and g("co_supervisor")!=""{(row-title([副指导教师：]),g("co_supervisor"))}else{()},
        row-title(if professional{[专业类别：]}else{[学科名称：]}),g("major"),
        row-title([答辩日期：]),g("defence_date"),row-title([培养单位：]),if meta.is_blind{""}else{g("department")},row-title([学位授予单位：]),[南方科技大学])
      v(20mm)
    })
    page(..paper,header:none,footer:none,numbering:none,{
      set text(font:latin-serif,size:16pt,lang:"en")
      set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:0pt)
      v(15mm)
      centered(upper(en-title),font:latin-serif,size:22pt,bold:true)
      v(25mm)
      centered([A dissertation submitted to],font:latin-serif)
      centered([Southern University of Science and Technology],font:latin-serif)
      v(10pt)
      centered([in partial fulfilment of the requirements],font:latin-serif)
      let en-degree=if g("degree_name_en")!=""{g("degree_name_en")}else if phd{if professional{"Doctor"}else{"Doctor of Philosophy"}}else{"Master"}
      centered([for the #(if professional{"professional "}else{""})degree of],font:latin-serif)
      centered(en-degree,font:latin-serif)
      if g("major_en")!=""{centered([in],font:latin-serif);centered(g("major_en"),font:latin-serif)}
      v(1fr)
      if not meta.is_blind{
        centered([by],font:latin-serif)
        centered(g("author_en"),font:latin-serif)
        v(16pt)
        centered([Supervisor: #g("supervisor_en")],font:latin-serif,size:15pt)
        if g("co_supervisor_en")!=""{centered([Co-supervisor: #g("co_supervisor_en")],font:latin-serif,size:15pt)}
      }
      v(20mm)
      centered(g("date_en"),font:latin-serif)
    })
  }
  if not meta.is_blind and (has("reviewers") or g("reviewer_list")!="" or g("committee_chair")!="" or g("committee_members")!=""){
    page(..paper,header:none,footer:none,numbering:none,{
      centered([学位论文公开评阅人和答辩委员会名单],font:zh-sans,bold:true)
      v(18pt)
      if has("reviewers"){s("reviewers")}else{
        let person(x)={let f=x.split("|");(f.at(0,default:""),f.at(1,default:""),f.at(2,default:""))}
        centered([公开评阅人名单],size:14pt,font:zh-sans,bold:true)
        v(6pt)
        if g("reviewer_list")==""{centered([无（全隐名评阅）],size:12pt)}else{
          table(columns:(1fr,1fr,2fr),align:center+horizon,stroke:none,inset:5pt,[姓名],[职称],[工作单位],..g("reviewer_list").split("\n").filter(x=>x!="").map(person).flatten())
        }
        v(24pt)
        centered([答辩委员会名单],size:14pt,font:zh-sans,bold:true)
        v(6pt)
        table(columns:(25mm,30mm,25mm,1fr),align:center+horizon,stroke:none,inset:5pt,[职务],[姓名],[职称],[工作单位],
          ..if g("committee_chair")!=""{([主席],..person(g("committee_chair")))}else{()},
          ..g("committee_members").split("\n").filter(x=>x!="").map(x=>([委员],..person(x))).flatten(),
          ..if g("committee_secretary")!=""{([秘书],..person(g("committee_secretary")))}else{()})
      }
    })
  }
  if not meta.is_blind and (candidate!="" and work or has("declaration") or has("authorization")){
    page(..paper,header:none,footer:none,numbering:none,{
      centered([南方科技大学学位论文原创性声明和使用授权说明],size:16pt,font:zh-sans,bold:true)
      v(18pt)
      centered([南方科技大学学位论文原创性声明],size:14pt,font:zh-sans,bold:true)
      v(6pt)
      if has("declaration"){s("declaration")}else{
        [本人郑重声明：所提交的学位论文是本人在导师指导下独立进行研究工作所取得的成果。除了特别加以标注和致谢的内容外，论文中不包含他人已发表或撰写过的研究成果。对本人的研究做出重要贡献的个人和集体，均已在文中作了明确的说明。本声明的法律结果由本人承担。]
      }
      v(15pt)
      grid(columns:(1fr,1fr),align:left+top,[作者签名：],[日期：])
      v(20pt)
      centered([南方科技大学学位论文使用授权书],size:14pt,font:zh-sans,bold:true)
      v(6pt)
      if has("authorization"){s("authorization")}else{
        [本人完全了解南方科技大学有关收集、保留、使用学位论文的规定，即：]
        block(width:100%,[1. 按学校规定提交学位论文的电子版本。])
        block(width:100%,[2. 学校有权保留并向国家有关部门或机构送交学位论文的电子版，允许论文被查阅。])
        block(width:100%,[3. 在以教学与科研服务为目的前提下，学校可以将学位论文的全部或部分内容存储在有关数据库提供检索，并可采用数字化、云存储或其他存储手段保存本学位论文。])
        block(width:100%,[（1）在本论文提交当年，同意在校园网内提供查询及前十六页浏览服务。])
        block(width:100%,[（2）在本论文提交 □ 当年 / □ #(if g("authorization_delay")==""{"____"}else{g("authorization_delay")}) 年以后，同意向全社会公开论文全文的在线浏览和下载。])
        block(width:100%,[4. 保密的学位论文在解密后适用本授权书。])
      }
      v(14pt)
      grid(columns:(1fr,1fr),align:left+top,[作者签名：],[日期：])
      v(12pt)
      grid(columns:(1fr,1fr),align:left+top,[指导教师签名：],[日期：])
    })
  }
  let recto()={
    [#metadata(none)<sustech-blank-before>]
    pagebreak(to:"odd",weak:true)
    [#metadata(none)<sustech-blank-after>]
  }
  let blank(p)=query(<sustech-blank-before>).any(m=>m.location().page()==p - 1) and query(<sustech-blank-after>).any(m=>m.location().page()==p + 1)
  let header=context{
    if blank(here().page()){return}
    let h=query(heading.where(level:1)).filter(x=>x.location().page()<=here().page()).last(default:none)
    let title=if h==none{[]}else if h.numbering==none{h.body}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}
    centered(title,size:10.5pt,font:if english{latin-serif}else{zh-serif})
    v(1pt)
    line(length:100%,stroke:.5pt)
  }
  let folio(fmt)=context{
    if blank(here().page()){return}
    if query(<sustech-table-cont>).any(m=>m.location().page()==here().page()+1){
      place(top+right,dy:-8pt,text(if english{"Continued on next page"}else{"续下页"},size:10.5pt))
    }
    centered(numbering(fmt,counter(page).get().first()),size:10.5pt,font:latin-serif)
  }
  let section(t,listed:true,font:zh-sans)={
    show heading:it=>block(sticky:true,above:24pt,below:18pt,centered(it.body,size:16pt,font:font,bold:true))
    heading(t,numbering:none,outlined:listed)
  }
  if has("abstract") or has("abstract-en") or heads{
    set page(..paper,header:header,header-ascent:8mm,footer:folio("I"),footer-descent:8mm,numbering:"I")
    counter(page).update(1)
    if has("abstract"){
      section([摘　要])
      s("abstract")
      if meta.keywords_list.len()>0{
        v(20pt)
        block({set par(first-line-indent:0pt);text([关键词：],font:zh-sans);meta.keywords_list.join("；")})
      }
      if has("abstract-en") or heads{pagebreak(weak:true)}
    }
    if has("abstract-en"){
      set text(font:latin-serif,lang:"en")
      section([Abstract],font:latin-sans)
      s("abstract-en")
      if meta.keywords_en_list.len()>0{v(20pt);block({set par(first-line-indent:0pt);strong([Keywords: ]);meta.keywords_en_list.join("; ")})}
      if heads{pagebreak(weak:true)}
    }
    if heads{
      section(if english{[Contents]}else{[目　录]},listed:false,font:if english{latin-sans}else{zh-sans})
      show outline.entry:set text(font:zh-serif,size:12pt)
      show outline.entry.where(level:1):set text(font:if english{latin-serif}else{zh-sans},weight:"bold")
      show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      outline(title:none,depth:3,indent:1em)
      if has("symbols"){pagebreak(weak:true);section(if english{[Symbols and abbreviations]}else{[符号和缩略语说明]});s("symbols")}
    }
  }
  if work{if g("print_mode")==true{recto()}else{pagebreak(weak:true)}}
  set page(..paper,header:if work{header}else{none},header-ascent:8mm,footer:if work{folio("1")}else{none},footer-descent:8mm,numbering:if work{"1"}else{none})
  if work{counter(page).update(1);counter(footnote).update(0)}
  set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{if english{[CHAPTER #n.first()]}else{[第#n.first()章]}}else if n.len()==4{numbering("（1）",n.last())}else if n.len()==5{numbering("①",n.last())}else if n.len()==6{numbering("a.",n.last())}else{numbering("1.1",..n)}})
  show heading:set text(font:if english{latin-sans}else{zh-sans},size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:0pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:24pt,below:18pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:2):set block(above:24pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(size:13pt)
  show heading.where(level:3):set block(above:12pt,below:6pt,sticky:true)
  let chapter-num(n)=[#counter(heading).get().first()-#n]
  show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[图]},numbering:chapter-num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]},numbering:chapter-num,gap:6pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:if english{latin-serif}else{zh-serif},size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:zh-serif,size:11pt)
  show table:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
  set table(inset:(x:4pt,y:3pt),align:center+horizon,stroke:(_,y)=>if y==0{(top:1.5pt,bottom:1pt)})
  set math.equation(supplement:if english{[Equation]}else{[式]},numbering:n=>[(#chapter-num(n))],number-align:right)
  let numeric=g("style") in (none,"","china-national-standard-gb-t-7714-2015-numeric","china-national-standard-gb-t-7714-2025-numeric","chinese-gb7714-2005-numeric")
  show link:it=>{
    show regex("\\[[0-9, –-]+\\]"):x=>if numeric{super(x)}else{x}
    it
  }
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let first=true
  let conclusion=false
  for x in body{
    if x==none{continue}
    if x.func()==heading and x.at("depth",default:1)==1{
      if not first{pagebreak(weak:true)}
      first=false
      reset()
      conclusion=x.body in ([结论],[结　论],[Conclusion],[Conclusions])
    }
    if conclusion and x.func()==heading{
      set heading(numbering:none)
      x
    }else{x}
  }
  let end(t)={pagebreak(weak:true);heading(t,numbering:none,outlined:true)}
  if has("bibliography"){
    end(if english{[References]}else{[参考文献]})
    render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:8.5pt)
  }
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[#(if english{"Appendix"}else{"附录"}) #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    let app-num(n)=numbering("A-1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:n=>[(#app-num(n))])
    let children=seq(s("appendix"))
    if not children.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading([附录 A],numbering:none,outlined:true)}
    let first=true
    for x in children{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{
        if not first{pagebreak(weak:true)}
        first=false
        reset()
      }
      x
    }
  }
  if not meta.is_blind and has("acknowledgements"){end(if english{[Acknowledgements]}else{[致　谢]});s("acknowledgements")}
  if not meta.is_blind and (has("vita") or has("publications") or g("no_publications")==true){
    end(if english{[Curriculum vitae and academic achievements]}else{[个人简历、在学期间完成的相关学术成果]})
    let sub(t)=block(sticky:true,above:24pt,below:6pt,{set par(first-line-indent:0pt);text(t,size:14pt,font:if english{latin-sans}else{zh-sans})})
    if has("vita"){sub(if english{[Curriculum vitae]}else{[个人简历]});s("vita")}
    if has("publications") or g("no_publications")==true{
      sub(if english{[Academic achievements]}else{[在学期间完成的相关学术成果]})
      if has("publications"){s("publications")}else{if english{[None]}else{[无]}}
    }
  }
}
