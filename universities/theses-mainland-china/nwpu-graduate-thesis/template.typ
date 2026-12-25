#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let d=g("degree")
  let phd=d.starts-with("doctor")
  let professional=d.ends-with("professional")
  let degree=if phd{"博士"}else{"硕士"}
  let english=meta.lang.starts-with("en")
  let zh-title=if english and g("title_zh")!=""{g("title_zh")}else{meta.title}
  let en-title=if english{meta.title}else{g("title_en")}
  let major-label=if professional{"专业领域"}else{"学科专业"}
  let paper=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,x:25mm))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let parts=seq(slots.body)
  let heads=parts.any(x=>x!=none and x.func()==heading)
  let work=parts.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let centered(t,size:15pt,font:zh-serif,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text(t,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let recto()={
    [#metadata(none)<nwpu-before-blank>]
    pagebreak(to:"odd",weak:true)
    [#metadata(none)<nwpu-after-blank>]
  }
  let blank(p)=query(<nwpu-before-blank>).any(m=>m.location().page()==p - 1) and query(<nwpu-after-blank>).any(m=>m.location().page()==p + 1)
  let continued=(page,last)=>if page>0{context{
    let f=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if f!=none{
      centered([#f.supplement#(if english{h(.25em)}else{[]})#numbering(f.numbering,..f.counter.at(f.location()))#(if english{" (continued)"}else{"（续）"})],size:10.5pt)
      v(5pt)
    }
  }}
  show:oni-academic-defaults.with(continued:continued)
  let full-width(c)={
    if c.func()==table{
      let fs=c.fields()
      let kids=fs.remove("children")
      let cols=fs.remove("columns")
      let widths=cols.map(v=>if v==auto{1fr}else{v})
      table(columns:widths,..fs,..kids)
    }else if c.has("children"){
      c.children.map(full-width).join()
    }else{c}
  }
  show:oni-figures.with(layout:p=>{
    let content=if p.above{full-width(p.body)}else{p.body}
    p.words
    if p.above{
      block(sticky:true,above:7pt,below:6pt,p.captions)
      content
    }else{
      content
      block(above:6pt,below:7pt,p.captions)
    }
    if p.note!=none{block(above:4pt,align(left,text(p.note,size:10.5pt)))}
    p.footnotes
  })
  set document(title:meta.title,author:if candidate==""{()}else{(candidate,)})
  set text(font:if english{latin-serif}else{zh-serif},size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8pt,spacing:8pt)
  let underline(x)=block(width:100%,stroke:(bottom:.5pt),inset:(x:2pt,bottom:3pt),align(left,x))
  page(..paper,header:none,footer:none,numbering:none,{
    set text(font:zh-serif,size:16pt)
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    align(right,grid(columns:(29mm,28mm),stroke:.6pt,inset:3pt,align:left+top,
      [学校代码],[10699],[分 类 号],g("clc"),[密　级],g("confidentiality"),[学　号],if meta.is_blind{""}else{g("student_id")}))
    v(12mm)
    centered([西北工业大学],size:18pt,font:zh-sans)
    v(9pt)
    centered(degree+"学位论文",size:28pt,font:zh-sans)
    v(20mm)
    grid(columns:(22mm,1fr),align:left+top,[#text(font:zh-sans,size:22pt)[题目]],underline(text(zh-title,font:zh-sans,size:22pt)))
    v(10mm)
    if not meta.is_blind{
      align(center,grid(columns:(20mm,53mm),align:left+top,[作者],underline(candidate)))
      v(13mm)
      grid(columns:(43mm,1fr),row-gutter:5pt,align:left+top,
        major-label,underline(g("major")),[指导教师],underline(g("supervisor")),[培养单位],underline(g("department")),[申请日期],underline(g("date")))
    }
  })
  if candidate!="" or work or has("abstract") or has("abstract-en"){
    page(..paper,header:none,footer:none,numbering:none,{
      set text(font:zh-serif,size:16pt)
      set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:0pt)
      v(10mm)
      centered([西 北 工 业 大 学],size:16pt)
      v(12pt)
      centered(if phd{[博 士 学 位 论 文]}else{[硕 士 学 位 论 文]},size:26pt)
      v(48mm)
      grid(columns:(24mm,1fr),align:left+top,[#text(size:22pt)[题目：]],underline(text(zh-title,size:22pt)))
      v(35mm)
      if not meta.is_blind{
        align(center,block(width:115mm,grid(columns:(36mm,1fr),row-gutter:11pt,align:left+top,
          major-label+"：",underline(g("major")),[作　者：],underline(candidate),[指导教师：],underline(g("supervisor")))))
      }
      v(1fr)
      centered(g("date"),size:16pt)
      v(8mm)
    })
    page(..paper,header:none,footer:none,numbering:none,{
      set text(font:latin-serif,size:15pt,lang:"en")
      set par(first-line-indent:0pt,justify:false,leading:7.5pt,spacing:0pt)
      v(12mm)
      centered([#strong(text(size:22pt)[Title: ])#text(size:16pt,en-title)],font:latin-serif)
      v(23mm)
      centered([By],font:latin-serif,bold:true)
      centered(if meta.is_blind{""}else{g("author_en")},font:latin-serif)
      v(8pt)
      centered([Under the Supervision of Professor],font:latin-serif,bold:true)
      centered(if meta.is_blind{""}else{g("supervisor_en")},font:latin-serif)
      v(36mm)
      centered([A Dissertation Submitted to],font:latin-serif)
      centered([Northwestern Polytechnical University],font:latin-serif)
      v(14pt)
      centered([In Partial Fulfillment of The Requirement],font:latin-serif)
      centered([For The Degree of],font:latin-serif)
      centered([#(if phd{"Doctor"}else{"Master"}) of #strong(g("major_en"))],font:latin-serif)
      v(1fr)
      centered([Xi’an P. R. China],font:latin-serif)
      centered(g("date_en"),font:latin-serif)
      v(12mm)
    })
  }
  if not meta.is_blind and (has("reviewers") or g("reviewer_list")!="" or g("committee_chair")!="" or g("committee_members")!=""){
    page(..paper,header:none,footer:none,numbering:none,{
      centered([学位论文评阅人和答辩委员会名单],size:16pt,font:zh-sans)
      v(20pt)
      if has("reviewers"){s("reviewers")}else{
        let person(x)={let fs=x.split("|");(fs.at(0,default:""),fs.at(1,default:""),fs.at(2,default:""))}
        centered([学位论文评阅人名单],size:14pt,font:zh-sans)
        v(8pt)
        table(columns:(30mm,35mm,1fr),stroke:none,align:left+top,inset:5pt,
          [姓名],[职称],[工作单位],..g("reviewer_list").split("\n").filter(x=>x!="").map(person).flatten())
        v(22pt)
        centered([答辩委员会名单],size:14pt,font:zh-sans)
        v(12pt)
        [答辩日期　#g("defence_date")]
        table(columns:(28mm,28mm,28mm,1fr),stroke:none,align:left+top,inset:5pt,
          [答辩委员会],[姓名],[职称],[工作单位],[主席],..person(g("committee_chair")),
          ..g("committee_members").split("\n").filter(x=>x!="").map(x=>([委员],..person(x))).flatten(),
          [秘书],..person(g("committee_secretary")))
      }
    })
  }
  let running-title(t)=block(width:100%,{
    centered(t,size:9pt)
    v(1pt)
    stack(dir:ttb,spacing:1pt,line(length:100%,stroke:.5pt),line(length:100%,stroke:1.5pt))
  })
  let current-header=context{
    let physical=here().page()
    if blank(physical){return}
    let h=query(heading.where(level:1)).filter(x=>x.location().page()<=physical).last(default:none)
    let title=if h==none{[]}else if h.numbering==none{h.body}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}
    running-title(if calc.odd(counter(page).get().first()){title}else{"西北工业大学"+degree+"学位论文"})
  }
  let folio(fmt)=context if not blank(here().page()){centered(numbering(fmt,counter(page).get().first()),size:9pt,font:latin-serif)}
  let section(t,listed:true,font:zh-sans,bold:false)={
    show heading:it=>block(sticky:true,above:10pt,below:20pt,centered(it.body,size:16pt,font:font,bold:bold))
    heading(t,numbering:none,outlined:listed)
  }
  if has("abstract") or has("abstract-en") or heads{
    recto()
    set page(..paper,header:current-header,header-ascent:10.4mm,footer:folio("I"),footer-descent:7.9mm,numbering:"I")
    counter(page).update(1)
    if has("abstract"){
      section([摘　要])
      if not meta.is_blind and g("funding")!=""{footnote(numbering:_=>[],text(g("funding"),size:10.5pt))}
      s("abstract")
      if meta.keywords_list.len()>0{
        v(12pt)
        block({set par(first-line-indent:0pt);text([关键词：],font:zh-sans);meta.keywords_list.join("；")})
      }
      if has("abstract-en") or heads{recto()}
    }
    if has("abstract-en"){
      set text(font:latin-serif,lang:"en")
      section([Abstract],font:latin-serif,bold:true)
      if not meta.is_blind and g("funding_en")!=""{footnote(numbering:_=>[],text(g("funding_en"),size:10.5pt))}
      s("abstract-en")
      if meta.keywords_en_list.len()>0{v(12pt);block({set par(first-line-indent:0pt);strong([Key words: ]);meta.keywords_en_list.join("; ")})}
      if heads{recto()}
    }
    if heads{
      section(if english{[Contents]}else{[目　录]},listed:false,font:if english{latin-serif}else{zh-sans},bold:english)
      show outline.entry:set text(font:zh-serif,size:12pt)
      show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      outline(title:none,depth:3,indent:2em)
    }
  }
  if work{recto()}
  set page(..paper,header:if work{current-header}else{none},header-ascent:10.4mm,footer:if work{folio("1")}else{none},footer-descent:7.9mm,numbering:if work{"1"}else{none})
  if work{counter(page).update(1);counter(footnote).update(0)}
  set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{if english{[Chapter #n.first()]}else{[第#n.first()章]}}else{numbering("1.1",..n)}})
  show heading:set text(font:if english{latin-serif}else{zh-sans},size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:0pt)
  show heading:set block(above:10pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set block(above:22pt,below:22pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  let chapter-num(n)=[#counter(heading).get().first()-#n]
  show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[图]},numbering:chapter-num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]},numbering:chapter-num,gap:6pt)
  show figure:set block(above:7pt,below:7pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set table(inset:4pt,align:center+horizon,stroke:(_,y)=>if y==0{(top:1.5pt,bottom:1pt)})
  set math.equation(supplement:if english{[Equation]}else{[式]},numbering:n=>[(#chapter-num(n))],number-align:right)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let first=true
  for x in parts{
    if x==none{continue}
    if x.func()==heading and x.at("depth",default:1)==1{
      if not first{recto()}
      first=false
      reset()
    }
    x
  }
  let end(t)={recto();heading(t,numbering:none,outlined:true)}
  if has("bibliography"){
    end(if english{[References]}else{[参考文献]})
    render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt)
  }
  if has("appendix"){
    recto()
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
        if not first{recto()}
        first=false
        reset()
      }
      x
    }
  }
  if not meta.is_blind and has("acknowledgements"){end(if english{[Acknowledgements]}else{[致　谢]});s("acknowledgements")}
  if not meta.is_blind and has("publications"){end([在学期间取得的学术成果和参加科研情况]);s("publications")}
  if not meta.is_blind and (candidate!="" and work or has("authorization") or has("declaration")){
    recto()
    set page(..paper,header:none,footer:none,numbering:none)
    set text(font:zh-serif,size:12pt)
    set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt)
    centered([西北工业大学],size:14pt,bold:true)
    centered([学位论文使用授权声明],size:14pt,bold:true)
    v(10pt)
    if has("authorization"){s("authorization")}else{
      [本人完全了解学校有关保护知识产权的规定，即：研究生在校攻读学位期间论文工作的知识产权单位属于西北工业大学。学校有权保留并向国家有关部门或机构送交论文的复印件和电子版。本人允许论文被查阅和借阅。学校可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。同时本人保证，毕业后结合学位论文研究课题再撰写的文章一律注明作者单位为西北工业大学。]
      [本学位论文属于（在以下方框内打“√”）：]
      [□ 保密论文，保密期（　年　月　日至　年　月　日）。]
      [□ 公开论文。]
    }
    v(15pt)
    grid(columns:(1fr,1fr),align:left+top,[学位论文作者签名：],[指导教师签名：],[　　　年　月　日],[　　　年　月　日])
    v(12pt)
    line(length:100%)
    v(10pt)
    centered([西北工业大学],size:14pt,bold:true)
    centered([学位论文原创性声明],size:14pt,bold:true)
    v(10pt)
    if has("declaration"){s("declaration")}else{
      [秉承学校严谨的学风和优良的科学道德，本人郑重声明：所呈交的学位论文，是本人在导师的指导下进行研究工作所取得的成果。尽我所知，除文中已经注明引用的内容和致谢的地方外，本论文不包含任何其他个人或集体已经公开发表或撰写过的研究成果，不包含本人或他人已申请学位或其他用途使用过的成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人学位论文与资料若有不实，愿意承担一切相关的法律责任。]
    }
    v(14pt)
    align(right,[学位论文作者签名：　　　　　　　　])
    align(right,[　　　年　月　日])
  }
}
