#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let p(k,default:"")=meta.at(k,default:default)
  let named=not meta.is_blind
  let author=if named{meta.authors.map(a=>a.name)}else{()}
  let minor=p("minor",default:false)
  let geo=(top:25mm,left:25mm,right:20mm,bottom:20mm)
  let face=latin-serif+zh-serif
  let black=latin-sans+zh-sans
  let body-title(t)=align(center,text(font:black,size:15pt,weight:"bold",t))
  let th(n)=if n.len()==1{[第#numbering("一",n.first())章]}else{numbering("1.1",..n)}
  set document(title:meta.title,author:author)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:9.6pt,spacing:9.6pt)
  let row(k,v)=grid(columns:(38mm,1fr),k,block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),if v==none{[]}else{str(v)}))
  if named{
    page(paper:"a4",margin:geo,header:none,footer:none)[
      #set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      #v(21pt)
      #align(center,text(font:black,size:25pt,weight:"bold")[本 科 毕 业 论 文 （设 计）])
      #v(7pt)
      #align(center,text(size:15pt,if minor{[（辅修专业）]}else{[（主修专业）]}))
      #v(33pt)
      #align(center,text(size:22pt,font:black,weight:"bold",meta.title))
      #if p("title_en")!=""{v(12pt);align(center,text(size:16pt,font:latin-serif,weight:"bold",p("title_en")))}
      #v(36pt)
      #align(center,block(width:120mm)[
        #set text(size:14pt)
        #row([姓　　名：],author.join("、"))#v(10pt)
        #row([学　　号：],p("student_id"))#v(10pt)
        #row([学　　院：],p("school"))#v(10pt)
        #row([专　　业：],p("major"))#v(10pt)
        #row([年　　级：],p("grade"))#v(10pt)
        #row([校内指导教师：],p("supervisor"))#v(10pt)
        #row([校外指导教师：],p("external_supervisor"))
      ])
      #v(35pt)
      #align(center,text(size:14pt,p("date_zh")))
    ]
  }
  let signed=p("declaration_pdf")
  let folio(form)=context align(center,text(font:latin-serif,size:9pt,counter(page).display(form)))
  let blank-inserted()={
    let here-page=here().page()
    let left=query(<xmu-break-before>)
    let right=query(<xmu-break-after>)
    left.zip(right).any(((a,b))=>a.location().page() < here-page and here-page < b.location().page())
  }
  let head=context if not blank-inserted(){
    let now=here().page()
    let prev=query(heading).filter(q=>q.level==1 and q.location().page() <= now)
    let q=if prev.len()>0{prev.last()}else{none}
    let val=if calc.even(now) or q==none{meta.title}else if q.numbering==none{q.body}else{[#numbering(q.numbering,..counter(heading).at(q.location()))#h(1em)#q.body]}
    align(center,text(size:9pt,val))
  }
  let body-folio(form)=context if not blank-inserted(){folio(form)}
  set page(paper:"a4",margin:geo,header:head,footer:body-folio("I"))
  counter(page).update(1)
  let mark(t)=heading(numbering:none,t)
  show heading: set text(font:black,weight:"bold",size:12pt)
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1): set align(center)
  show heading.where(level:1): set text(size:15pt)
  show heading.where(level:1): set block(above:8pt,below:15pt)
  show heading.where(level:2): set text(size:14pt)
  if named{
    if signed!=""{oni-embed-pdf-pages(signed);pagebreak(weak:true)}
    else{
      mark([厦门大学本科学位论文诚信承诺书])
      v(24pt)
      [本人呈交的学位论文是在导师指导下独立完成的研究成果。本人在论文写作中参考其他个人或集体已经发表的研究成果，均在文中以适当方式明确标明，并符合相关法律规范及《厦门大学本科毕业论文（设计）规范》。]
      if p("project")!="" or p("grant")!="" or p("lab")!="" {
        parbreak()
        [该学位论文为（#p("project")）课题（组）的研究成果，获得（#p("grant")）课题（组）经费或实验室的资助，在（#p("lab")）实验室完成。]
      }
      parbreak()
      [本人承诺辅修专业毕业论文（设计）（如有）的内容与主修专业不存在相同与相近情况。]
      v(55pt)
      align(center)[学生声明（签名）：　　　　　　\ 年　　月　　日]
      pagebreak(weak:true)
    }
    if "acknowledgements" in slots{mark([致谢]);slots.acknowledgements;pagebreak(weak:true)}
  }
  if "abstract" in slots{
    mark([摘要]);slots.abstract
    if meta.keywords_list.len()>0{
      parbreak();v(8pt);[#text(font:black,weight:"bold")[关键词：]#meta.keywords_list.join("；")]
    }
    pagebreak(weak:true)
  }
  if "abstract-en" in slots{
    set text(font:latin-serif)
    show heading:set text(font:latin-serif,weight:"bold")
    mark([Abstract]);slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{parbreak();v(8pt);[*Keywords:* #meta.keywords_en_list.join("; ")]}
    pagebreak(weak:true)
  }
  let en-pairs=p("english_headings").split("\n").map(x=>x.split("|")).filter(x=>x.len()==2)
  let toc(en:false)={
    heading(numbering:none,outlined:false,if en{text(font:latin-serif)[Contents]}else{[目录]})
    context{
      let start=query(<xmu-start>)
      let first=if start.len()>0{start.first().location().page()}else{100000}
      for e in query(heading).filter(q=>q.outlined and q.level<=3){
        let loc=e.location()
        let d=e.level
        let raw=if e.body.has("text"){e.body.text}else{""}
        let choices=("摘要":"Chinese Abstract","Abstract":"Abstract","致谢":"Acknowledgements","参考文献":"References","附录":"Appendix","厦门大学本科学位论文诚信承诺书":"Integrity Undertaking","绪论":"Introduction","引言":"Introduction","方法":"Methods","结果":"Results","结论":"Conclusion","讨论":"Discussion")
        let custom=en-pairs.find(x=>x.first()==raw)
        let title=if not en{e.body}else if custom!=none{custom.last()}else{choices.at(raw,default:e.body)}
        let idx=counter(heading).at(loc)
        let section=query(<xmu-appendix-start>)
        let appendix=section.len()>0 and loc.page() >= section.first().location().page()
        let label-text=if e.numbering==none{[]}else if en and d==1{
          if appendix{[Appendix #numbering("A",idx.first())#h(.55em)]}else{[Chapter #idx.first()#h(.55em)]}
        }else if en and appendix{[#numbering("A1.1",..idx)#h(.55em)]}else{[#numbering(e.numbering,..idx)#h(.55em)]}
        let n=counter(page).at(loc).first()
        let font=if en{latin-serif+zh-serif}else if d<=2{black}else{face}
        let fmt=if loc.page() < first{"I"}else{"1"}
        block(width:100%,below:6pt,link(loc,[
          #h((d - 1)*12pt)#text(font:font,weight:if d<=2{"bold"}else{"regular"},size:if d==1{14pt}else{12pt})[#label-text#title]
          #h(.4em)#box(width:1fr,repeat[.])#h(.4em)#numbering(fmt,n)
        ]))
      }
    }
  }
  toc()
  pagebreak(weak:true)
  toc(en:true)
  let clear-to-odd()={
    [#metadata(none)<xmu-break-before>]
    pagebreak(weak:true,to:"odd")
    [#metadata(none)<xmu-break-after>]
  }
  clear-to-odd()
  set page(footer:body-folio("1"))
  counter(page).update(1)
  [#metadata(none)<xmu-start>]
  set heading(numbering:(..ns)=>th(ns.pos()))
  show figure.where(kind:image):set figure(numbering:"1",supplement:[图])
  show figure.where(kind:table):set figure(numbering:"1",supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:face,size:10.5pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show table:set text(size:10.5pt)
  set table(inset:(x:.4em,y:3pt))
  set footnote(numbering:"①")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:table):f=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      let n=if repr(t.columns).starts-with("("){t.columns.len()}else{t.columns}
      let first=if h==none{none}else{h.at("children",default:()).at(0,default:none)}
      let added=first!=none and first.func()==table.cell and first.at("inset",default:auto)==0pt and first.at("colspan",default:1)==n
      if h==none or h.func()!=table.header or added{t}else{
        let cont=table.cell(colspan:n,inset:0pt,context{
          if here().page()>f.location().page() and f.caption!=none{
            block(inset:(bottom:5pt),align(center,text(font:face,size:10.5pt,weight:"bold",[表#numbering(f.numbering,..f.caption.counter.at(f.location()))（续）])))
          }
        })
        table(columns:t.columns,rows:t.rows,inset:t.inset,align:t.align,stroke:none,table.header(cont,table.hline(stroke:.9pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.9pt))
      }
    }
    f
  }
  let chapters(doc, appendix:false)={
    let children=if doc.func()==[].func(){doc.children}else{(doc,)}
    let seen=false
    let ch=0
    for x in children{
      if x.func()==heading and x.at("depth",default:1)==1{
        if seen{clear-to-odd()}
        seen=true
        ch+=1
        if appendix{
          counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        }
      }
      if appendix{
        let f(n)=numbering("A1",calc.max(1,ch),n)
        show figure.where(kind:image):set figure(numbering:f)
        show figure.where(kind:table):set figure(numbering:f)
        set math.equation(numbering:n=>[(#f(n))])
        x
      }else{x}
    }
  }
  chapters(slots.body)
  if slots.bibliography not in (none,[]){
    pagebreak(weak:true);mark([参考文献])
    render-bib(slots.bibliography,size:10.5pt,leading:6pt,entry-spacing:6pt)
  }
  if "appendix" in slots{
    clear-to-odd()
    [#metadata(none)<xmu-appendix-start>]
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let a=ns.pos()
      if a.len()==1{[附录 #numbering("A",a.first())]}else{[附 #numbering("A1.1",..a)]}
    })
    chapters(slots.appendix,appendix:true)
  }
}
