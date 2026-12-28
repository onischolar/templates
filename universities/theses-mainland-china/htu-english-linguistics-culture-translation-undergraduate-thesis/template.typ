#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": latin-serif, zh-serif, zh-sans
#let oni-template(meta: (:), slots: (:)) = {
  let f(k,d:"")=meta.at(k,default:d)
  let sn(k)=slots.at(k,default:[])
  let seen(t)=t not in ("",none,[],())
  let blind=f("is_blind")==true
  let aa=if blind {()} else {f("authors",d:())}
  let nz=aa.map(a=>a.name).join("、")
  let ne=aa.map(a=>a.at("name_en",default:"")).filter(seen).join(", ")
  let title=f("title")
  let chinese-title=title.contains(regex("[\\p{Han}]"))
  let zh=if seen(f("title_zh")) {f("title_zh")} else if chinese-title {title} else {""}
  let en=if seen(f("title_en")) {f("title_en")} else if not chinese-title {title} else {""}
  let kws=f("keywords_list",d:())
  let kse=f("keywords_en_list",d:())
  let margins=(x:31.7mm,y:25.4mm)
  let z=zh-serif.at(6)
  let sans=zh-sans.at(7)
  let eng=latin-serif.slice(0,2) + (z,)
  let br()=pagebreak(weak:true)
  let no(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,no(x))
  let t(x,size:12pt,font:eng,weight:"regular")=text(x,font:font,size:size,top-edge:size,bottom-edge:0pt,weight:weight)
  let ids=<htu-front-start>
  let mains=<htu-main-start>
  let tabs=<htu-list-of-tables-figures>
  let mark(l)=[#metadata(none)#l]
  let fol(loc)={
    let a=query(ids).first().location().page()
    let b=query(mains).first().location().page()
    let p=loc.page()
    if p>=b {str(p - b + 1)} else if p>=a {numbering("I",p - a + 1)} else {""}
  }
  set document(title:title,author:aa.map(a=>a.name))
  set text(font:eng,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(leading:8.8pt,spacing:8.8pt,first-line-indent:(amount:21pt,all:true),justify:true)
  set page(paper:"a4",margin:margins,header:none,footer:none)
  page[
    #set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    #grid(columns:(160pt,1fr),align:(top+left,top+right),pad(left:27pt,block(width:136.5pt,height:66.1pt,inset:(x:6pt,y:8pt),stroke:.6pt,
      t([河南师范大学#linebreak()本科毕业论文],size:14pt,font:sans))),
      t([学号：#if not blind {underline(f("student_id"))}],size:14pt,font:z))
    #v(109pt)
    #mid(t(zh,size:20pt,font:z,weight:"bold"))
    #v(1fr)
    #pad(left:70pt,right:72pt)[
      #let r=(
        ([学 院 名 称：],[外国语学院]),([专 业 名 称：],f("major")),
        ([年 级 班 别：],if blind {""} else {f("class_name")}),
        ([姓　　　名：],nz),([指 导 教 师：],if blind {""} else {f("supervisor")}),
      )
      #for (a,b) in r {
        grid(columns:(96pt,1fr),column-gutter:3pt,align:(left+top,left+top),
          t(a,size:15pt,font:sans),block(width:100%,below:4pt,{
            if seen(b){t(b,size:15pt,font:sans)}else{v(15pt)}
            line(length:100%,stroke:.5pt)
          }))
      }
    ]
    #v(26pt)
    #mid(t(f("completion_date"),size:16pt,font:z))
    #v(12pt)
  ]
  page[
    #set par(first-line-indent:0pt,justify:false,leading:9pt,spacing:9pt)
    #v(31pt)
    #mid(t(en,size:18pt,weight:"bold"))
    #v(64pt)
    #mid(t([A Thesis Submitted#linebreak()
    to Faculty of International Studies of#linebreak()
    Henan Normal University#linebreak()
    in Partial Fulfillment of the Requirements#linebreak()
    for the Degree of Bachelor of Arts],size:15pt))
    #v(43pt)
    #if not blind and (seen(ne) or seen(f("supervisor_en"))) {
      mid(t([#if seen(ne) {[By#linebreak()#ne]}#if seen(f("supervisor_en")) {[#linebreak()Supervisor: #f("supervisor_en")]}],size:15pt))
    }
    #v(27pt)
    #mid(t(f("completion_date_en"),size:15pt))
  ]
  page[
    #set text(font:z,size:14pt,top-edge:14pt,bottom-edge:0pt,lang:"zh")
    #set par(first-line-indent:(amount:28pt,all:true),leading:10pt,spacing:10pt,justify:true)
    #v(24pt)
    #mid(t([声  明],size:16pt,font:sans))
    #v(17pt)
    本论文的内容是在指导教师的指导下，由学生本人通过科学的研究方法完成的。论文所使用的数据等不存在抄袭他人成果的情况，学生本人对论文的内容和方法的真实性负全部责任。

    论文经导师审核，同意参加学院组织的本科生毕业论文答辩，并按照答辩意见对论文进行了修改和完善。

    本论文撰写格式符合相关规定，现经导师同意提交学校。论文所提交电子版和打印版一致。
    #v(40pt)
    #no(grid(columns:(1fr,1fr),[学生签名：],[指导教师签名：]))
    #v(24pt)
    #no(grid(columns:(1fr,1fr),[　年　　月　　日],[　年　　月　　日]))
  ]
  let pagetitle(c,font:eng)=block(width:100%,above:12pt,below:12pt,sticky:true,mid(t(c,size:16pt,font:font,weight:"bold")))
  set page(header-ascent:5pt,
    header:block(width:100%)[#mid(t([河南师范大学本科毕业论文],size:10.5pt,font:z))#v(4pt)#line(length:100%,stroke:.5pt)],
    footer-descent:21pt,footer:context{mid(t(fol(here()),size:9pt))})
  mark(ids)
  let ca=<htu-cn-abstract>
  let ea=<htu-en-abstract>
  let bilingual=seen(sn("abstract-en"))
  if bilingual and seen(sn("abstract")) {
    mark(ca);pagetitle([摘  要],font:sans)
    {
      set text(font:z,lang:"zh")
      sn("abstract")
      if kws.len()>0 {parbreak();[#t([关键词：],font:sans,weight:"bold")#kws.join("；")] }
    }
    br()
  }
  let english-abstract=if bilingual {sn("abstract-en")} else {sn("abstract")}
  if seen(english-abstract) {
    mark(ea);pagetitle([Abstract]);english-abstract
    let en-kws=if bilingual or kse.len()>0 {kse}else{kws}
    if en-kws.len()>0 {parbreak();[#strong[Key Words:] #en-kws.join("; ")]}
    br()
  }
  let chap(..n)={
    let a=n.pos()
    if a.len()==1 {
      let words=("One","Two","Three","Four","Five","Six","Seven","Eight","Nine","Ten","Eleven","Twelve","Thirteen","Fourteen","Fifteen","Sixteen","Seventeen","Eighteen","Nineteen","Twenty")
      [Chapter #words.at(a.first() - 1,default:str(a.first()))]
    } else {numbering("1.1",..a)}
  }
  let headtext(hd)=context {
    if hd.numbering==none {hd.body} else {[#numbering(hd.numbering,..counter(heading).at(hd.location())) #hd.body]}
  }
  let tocrow(loc,c,level:1)=link(loc,block(width:100%,inset:(left:if level==1{0pt}else if level==2{24pt}else{24pt+15mm}),
    no([#if level==1 {strong(c)} else {c} #box(width:1fr,repeat([.])) #if level==1 {strong(fol(loc))} else {fol(loc)}])))
  let fats=selector(figure.where(kind:table)).or(figure.where(kind:image))
  context {
    let i=query(ca).at(0,default:none);let j=query(ea).at(0,default:none)
    let headings=query(heading).filter(h=>h.outlined and h.level<=3)
    if i!=none or j!=none or query(fats).len()>0 or headings.len()>0 {
      pagetitle([Table of Contents])
      if i!=none {tocrow(i.location(),t([摘要],font:sans))}
      if j!=none {tocrow(j.location(),[Abstract])}
      if query(fats).len()>0 {
        let k=query(tabs).at(0,default:none)
        if k!=none {tocrow(k.location(),[List of Tables and Figures])}
      }
      for h in headings {tocrow(h.location(),headtext(h),level:h.level)}
      br()
    }
  }
  context {
    if query(fats).len()>0 {
      mark(tabs);pagetitle([List of Tables and Figures])
      for (sel,n) in ((figure.where(kind:table),[List of Tables]),(figure.where(kind:image),[List of Figures])) {
        let qs=query(sel).filter(x=>x.caption!=none)
        if qs.len()>0 {
          no(strong(n))
          for q in qs {tocrow(q.location(),[#q.supplement#if q.numbering!=none {[ #q.counter.at(q.location()).first()]} #q.caption.body],level:2)}
        }
      }
      br()
    }
  }
  mark(mains)
  set heading(numbering:chap)
  show heading:hd=>{
    let c=headtext(hd)
    if hd.level==1 {pagetitle(c)} else {
      block(width:100%,above:if hd.level==2{6pt}else{4pt},below:4pt,sticky:true,
        no(t(c,size:if hd.level==2{14pt}else{12pt},weight:"bold")))
    }
  }
  show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.element.location(),r.element.body)}else{r}

  set table(stroke:(_,y)=>(top:if y==0{.75pt}else{none},bottom:if y==0{.45pt}else{none}),inset:4pt)
  show figure.where(kind:table):f=>{
    let t=f.body.at("children",default:(f.body,)).find(v=>v.func()==table)
    if t==none{f}else{
      let n=t.columns.len()
      let h=t.children.first(default:none)
      let has-head=h!=none and h.func()==table.header
      let nodes=if has-head{h.children+t.children.slice(1)}else{t.children}
      let count=nodes.filter(x=>x.func()!=table.hline and x.func()!=table.vline).map(x=>x.at("colspan",default:1)).sum(default:0)
      let rows=calc.ceil(count/n)
      set table(stroke:(_,y)=>(top:if y==0{.75pt}else{none},bottom:if y==rows - 1{.75pt}else if has-head and y==0{.45pt}else{none}))
      f
    }
  }
  show table:set par(first-line-indent:0pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:cp=>block(sticky:cp.kind==table,width:100%,mid(t([#cp.supplement#if cp.numbering!=none {[ #cp.counter.display(cp.numbering)]} #cp.body],size:10.5pt,weight:"bold")))
  sn("body")
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    br()
    heading(level:1,numbering:none,[References])
    let left=slots.bib_entries.filter(e=>e.at("lang",default:"en")!="zh")
    let right=slots.bib_entries.filter(e=>e.at("lang",default:"en")=="zh")
    manual-and-structured-bib(slots,entries:if slots.bib_entries.any(e=>e.label!=none){slots.bib_entries}else{left.sorted(key:e=>e.at("order",default:e.index))+right.sorted(key:e=>e.at("order",default:e.index))},
      mode:"hanging",hanging-indent:14pt,leading:8.8pt,entry-spacing:8.8pt)
  }
  if not blind and seen(sn("acknowledgements")) {
    br();heading(level:1,numbering:none,[Acknowledgements]);sn("acknowledgements")
  }
  if not blind and seen(f("publications")) {
    br();heading(level:1,numbering:none,[Publications]);f("publications")
  }
  if seen(sn("appendix")) {
    br()
    if sn("appendix").func()!=heading and not (sn("appendix").has("children") and sn("appendix").children.any(x=>x.func()==heading)) {
      heading(level:1,numbering:none,[Appendix A])
    }
    {
      set heading(numbering:none)
      set par(justify:false,first-line-indent:0pt)
      sn("appendix")
    }
  }
}
