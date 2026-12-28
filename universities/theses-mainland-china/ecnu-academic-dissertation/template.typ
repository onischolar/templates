#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  set footnote(numbering: page-footnotes("1"))
  let g(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let doctor=g("doctoral",d:false)
  let dname=if doctor{"博士"}else{"硕士"}
  let english=if doctor{"Doctoral Dissertation"}else{"Master’s Thesis"}
  let full=[华东师范大学#dname#[]学位论文]
  let author=if blind{""}else{meta.authors.map(a=>a.name).join("、")}
  let edge=25.4mm
  let m(c,n,font:zh-sans,w:"regular")=align(center,text(c,size:n,font:font,weight:w))
  let side(c)=page(paper:"a4",margin:edge,header:none,footer:none,c)
  set document(title:meta.title,author:if blind{()}else{meta.authors.map(a=>a.name)})
  set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:13pt,spacing:13pt,first-line-indent:(amount:2em,all:true),justify:true)
  if not blind and g("spine_only",d:false) and g("spine_width_mm",d:0)>0 {
    let w=g("spine_width_mm")*1mm
    let zz=(str(meta.title),author,"华东师范大学",g("application_year")).filter(x=>x!="")
    let n=zz.map(x=>x.clusters().len()).sum()
    let z=calc.min(14pt,w*.70,640pt/(n+10))
    return page(width:w,height:297mm,margin:(x:0pt,y:23mm),align(center+horizon,text(size:z,font:zh-serif,
      stack(spacing:2.6*z,..zz.map(x=>stack(spacing:0pt,..x.clusters()))))))
  }
  let fields(f,width:114mm,c:32mm)={
    let rows=f.filter(x=>x.last()!="")
    if rows.len()>0 {align(center,block(width:width,grid(columns:(c,1fr),row-gutter:11pt,
      ..rows.map(((a,b))=>(box([#a：]),block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),b))).flatten())))}
  }
  side({
    set text(top-edge:.85em,bottom-edge:.15em)
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    if g("cohort")!="" {
      let what=if g("equivalent",d:false){[#g("cohort")年度同等学力申请#dname#[]学位论文]}else{[#g("cohort")届研究生#dname#[]学位论文]}
      align(left,text(size:12pt,what))
    }
    grid(columns:(1fr,1fr),row-gutter:7pt,if g("classification")!=""{[分类号：#g("classification")]}else{[]},align(right,[学校代码：10269]),
      if not blind and g("confidential")!=""{[密　级：#g("confidential")　#g("confidential_until")]}else{[]},
      if not blind and g("student_id")!=""{align(right,[学　号：#g("student_id")])}else{[]})
    v(23pt)
    align(center,grid(columns:(36.72pt,170.28pt),column-gutter:2.28pt,align:bottom,
      image("assets/seal.jpeg",width:36.72pt),image("assets/wordmark.jpeg",width:170.28pt,height:27pt,fit:"stretch")))
    v(9pt);m([East China Normal University],11pt,font:latin-serif)
    v(22pt);m([#dname#[]学位论文],28pt,w:"bold")
    v(7pt);m(upper(english),17pt,font:latin-serif,w:"bold")
    v(0.65fr);m(meta.title,26pt,font:zh-serif,w:"bold")
    if g("subtitle")!="" {v(5pt);m([——#g("subtitle")],16pt,font:zh-serif)}
    v(.65fr)
    set text(size:14pt)
    fields((([院　　系],g("department")),([专　　业],g("major")),([研究方向],g("research")),
      ([指导教师],if blind{""}else{g("supervisor")}),([学位申请人],author)))
    v(.5fr)
    if g("submitted")!="" {m(g("submitted"),14pt,font:zh-serif,w:"bold")}
  })
  side({
    set text(font:latin-serif,size:14pt,top-edge:.84em,bottom-edge:.16em)
    set par(first-line-indent:0pt,leading:7pt,justify:false)
    grid(columns:(1fr,1fr),[ #english ],align(right,[University code: 10269]))
    if not blind and g("student_id")!="" {align(right,[Student ID: #g("student_id")])}
    v(58pt);m([East China Normal University],18pt,font:latin-serif,w:"bold")
    v(.8fr);if g("title_en")!="" {m(g("title_en"),16pt,font:latin-serif,w:"bold")}
    v(.8fr)
    fields((("Department",g("department_en")),("Major",g("major_en")),("Research direction",g("research_en")),
      ("Supervisor",if blind{""}else{g("supervisor_en")}),("Candidate",if blind{""}else{g("author_en") })),width:144mm,c:47mm)
    v(1fr);if g("submitted_en")!="" {m(g("submitted_en"),14pt,font:latin-serif)}
    v(8pt)
  })
  if "foreign-title-page" in slots {sheet(slots.at("foreign-title-page"))}
  if not blind and g("signed_statement")!="" {
    oni-embed-pdf-pages(g("signed_statement"),pages:(1,))
  } else {
    side({
      set text(top-edge:.84em,bottom-edge:.16em)
      set par(leading:7pt,spacing:7pt)
      v(20pt);m([华东师范大学学位论文原创性声明],16pt,w:"bold");v(20pt)
      [郑重声明：本人呈交的学位论文《#meta.title》，是在华东师范大学攻读#dname 学位期间，在导师的指导下进行的研究工作及取得的研究成果。除文中已经注明引用的内容外，本论文不包含其他个人已经发表或撰写过的研究成果。对本文的研究做出重要贡献的个人和集体，均已在文中作了明确说明并表示谢意。]
      v(14pt);[作者签名：　　　　　　　　　日期：　　 年　 月　 日]
      v(34pt);m([华东师范大学学位论文著作权使用声明],16pt,w:"bold");v(15pt)
      [《#meta.title》系本人在华东师范大学攻读学位期间在导师指导下完成的#dname 学位论文，本论文的著作权归本人所有。本人同意华东师范大学根据相关规定保留和使用此学位论文，并向主管部门和学校指定的相关机构送交学位论文的印刷版和电子版；允许学位论文进入华东师范大学图书馆及数据库被查阅、借阅；同意学校将学位论文加入全国博士、硕士学位论文共建单位数据库进行检索，将学位论文的标题和摘要汇编出版，采用影印、缩印或者其它方式合理复制学位论文。]
      v(10pt)
      [本学位论文属于（请勾选）：];parbreak()
      [□ 经校方审查核定的“内部”或“涉密”学位论文，于　　 年　 月　 日解密，解密后适用上述授权。];parbreak()
      [□ 不保密，适用上述授权。]
      v(16pt);[导师签名：　　　　　　　　本人签名：　　　　　　　　日期：]
    })
  }
  if not blind and "confidential-approval" in slots {sheet(slots.at("confidential-approval"))}
  if not blind {
    let members=g("committee_rows",d:())
    if members.len()>0 or "committee" in slots {
      side({
        v(13pt);m([#dname#[]学位论文答辩委员会成员名单],16pt,w:"bold");v(18pt)
        if members.len()>0 {
          table(columns:(1fr,1fr,2fr,1fr),stroke:.6pt,table.header([姓名],[职称],[单位],[备注]),
            ..members.map(r=>(r.at("name",default:""),r.at("title",default:""),r.at("institution",default:""),r.at("role",default:""))).flatten())
        }
        if "committee" in slots {slots.committee}
      })
    }
  }
  let is-two-sided=g("duplex",d:true)
  let footer(n)=context {
    align(if is-two-sided and calc.even(here().page()){left}else{right},text(size:10.5pt,font:latin-serif,counter(page).display(n)))
  }
  let header=stack(dir:ttb,spacing:4pt,m(full,10.5pt,font:zh-serif),line(length:100%,stroke:.55pt))
  set page(paper:"a4",margin:edge,header:header,footer:footer("I"),numbering:"I")
  counter(page).update(1)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-sans,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(sticky:true,above:12pt,below:12pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:2):set text(size:14pt)
  let section(c,b,list:true)={
    pagebreak(weak:true);heading(c,numbering:none,outlined:list);b
  }
  let kw(k,x,en:false)=if x.len()>0 {
    v(12pt)
    block({set par(first-line-indent:0pt);strong(k);h(.4em);x.join(if en{"; "}else{"；"})})
  }
  if "abstract" in slots {
    show heading:set text(size:15pt)
    section([内容摘要],{slots.abstract;kw([关键词：],meta.keywords_list)},list:false)
  }
  if "abstract-en" in slots {
    show heading:set text(size:15pt,font:latin-serif)
    set text(font:latin-serif,lang:"en")
    section([Abstract],{slots.at("abstract-en");kw([Keywords:],meta.keywords_en_list,en:true)},list:false)
  }
  {
    show outline.entry:set par(first-line-indent:0pt,leading:7pt)
    section([目　录],outline(title:none,depth:2,indent:1.2em),list:false)
  }
  if g("stem",d:false) or g("figures_and_tables",d:false) {
    section([插图清单],outline(target:figure.where(kind:image),title:none))
    section([附表清单],outline(target:figure.where(kind:table),title:none))
  }
  if "symbols" in slots {section([符号说明],slots.symbols)}
  pagebreak(weak:true)
  set page(numbering:"1",footer:footer("1"))
  counter(page).update(1)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set text(size:10.5pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt)
  set table(stroke:none,align:center+horizon)
  show figure.where(kind:table): f=>{
    show table:t=>{
      let h=t.children.first()
      if h.func()==table.header and not t.children.any(x=>x.func()==table.hline) {
        table(columns:t.columns,align:t.align,table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.55pt)),
          ..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    f
  }
  set math.equation(numbering:"(1)",supplement:[式])
  let body=slots.body
  let xs=if body.func()==[].func(){body.children}else{(body,)}
  for x in xs {
    if x.func()==heading and x.depth==1 and x.at("outlined",default:true) {pagebreak(weak:true)}
    x
  }
  if slots.bibliography!=none and slots.bibliography!=[] {section([参考文献],render-bib(slots.bibliography,size:12pt,leading:9pt,entry-spacing:6pt))}
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if "appendix" in slots {pagebreak(weak:true);render-appendix(slots.appendix)}
  if not blind and ("biography" in slots or "publications" in slots) {
    section([作者简历及科研成果],{if "biography" in slots {slots.biography};if "publications" in slots {slots.publications}})
  }
  if blind and "anonymous-results" in slots {section([匿名创新成果],slots.at("anonymous-results"))}
  if not blind and "acknowledgements" in slots {
    show heading:set text(font:zh-sans)
    set text(font:zh-sans)
    set par(leading:8pt,spacing:8pt)
    section([后记],slots.acknowledgements)
  }
}
