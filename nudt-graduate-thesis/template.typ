#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let named(k)=if blind{""}else{g(k)}
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  let phd=g("doctoral")==true
  let prof=not phd and g("professional")==true
  let deg=if phd{"博士"}else{"硕士"}
  let school="国防科技大学"
  let single=g("single_sided")==true
  let face=latin-serif+zh-serif
  let sans=latin-sans+zh-sans
  let fs=zh-fangsong
  let sheet=(paper:"a4",margin:(left:30mm,right:30mm,top:31mm,bottom:34.5mm))
  let cn(n)=numbering("一",n)
  let chapter(..xs)=if xs.pos().len()==1{[第#cn(xs.pos().first())章]}else{numbering("1.1",..xs.pos())}
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c,m:(left:30mm,right:30mm,top:26mm,bottom:34mm))=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let back()=if not single{leaf(box(width:0pt,height:0pt))}
  let under(c,f:fs,n:14pt)=block(width:100%,inset:(bottom:4pt,top:2pt),stroke:(bottom:.4pt),{
    cen(if c==""{box(width:1pt,height:1em)}else{c},n:n,font:f)
  })
  let stamp(loc)={
    let body=query(<nudt-body>).at(0,default:none)
    let abs=query(<nudt-abstract>).at(0,default:none)
    if body!=none and loc.page()>=body.location().page(){"1"}
    else if abs!=none and loc.page()>=abs.location().page(){"i"}
    else{"I"}
  }
  let blank-page(p)=(not single and
    query(<nudt-recto-tail>).any(e=>e.location().page()==p - 1) and
    query(<nudt-recto-start>).any(e=>e.location().page()==p + 1) and
    not query(<nudt-recto-start>).any(e=>e.location().page()==p))
  let header=context{
    if blank-page(here().page()){return}
    set par(spacing:0pt)
    if not blind{cen(school+deg+"学位论文",n:10.5pt)}else{box(height:10.5pt)}
    v(2.1pt);line(length:100%,stroke:1.5pt);v(3.4pt);line(length:100%,stroke:1.5pt)
  }
  let folio=context {
    if blank-page(here().page()){return}
    set par(spacing:0pt)
    line(length:100%,stroke:1pt);v(2.3pt)
    cen([第 #counter(page).display(stamp(here())) 页],n:10.5pt)
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.73pt,spacing:4.73pt,justify:true)
  leaf({
    let tiny(s)=text(s,size:10.5pt,font:fs)
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    grid(columns:(23mm,32mm,1fr,20mm,32mm),row-gutter:5mm,
      tiny("分类号"),under(g("class_code"),n:10.5pt),[],tiny("学号"),under(named("student_id"),n:10.5pt),
      tiny("U D C"),under(g("udc"),n:10.5pt),[],tiny("密级"),under(g("classification"),n:10.5pt))
    v(25mm);cen(deg+"学位论文",n:16pt,font:sans,w:"bold")
    v(10pt);cen(if prof{"（专业学位）"}else{"（学术学位）"},n:16pt,font:fs)
    v(12pt);cen(meta.title,n:22pt,font:face,w:"bold")
    v(1fr)
    let rows=((deg+"生姓名",ns.join("、")),(if prof{"专业学位类别"}else{"学科专业"},g("major")),
      (if prof{"专业学位领域"}else{"研究方向"},g("research")),
      ..(if prof{(("研究方向",g("professional_research")),)}else{()}),
      ("指导教师",named("advisor")),("协助指导教师",named("coadvisor")))
    align(center,grid(columns:(40mm,80mm),row-gutter:9pt,align:left+horizon,
      ..rows.map(((a,b))=>(text(a,font:sans,size:14pt),under(b))).flatten()))
    v(1.7fr)
    cen(if blind{box(height:16pt)}else{school},n:16pt,font:face,w:"bold")
    v(10pt);cen(g("date"),n:16pt,font:face,w:"bold")
  });back()
  leaf({
    set text(hyphenate:false)
    v(1.2fr);cen(g("title_en"),n:22pt,font:latin-serif,w:"bold")
    v(6.4fr)
    align(center,grid(columns:(auto,auto),column-gutter:4pt,row-gutter:6pt,align:right+top,
      ..(("Candidate:",named("student_en")),("Supervisor:",named("advisor_en")),
        ("Associate Supervisor:",named("coadvisor_en"))).map(((a,b))=>
          (text(a,font:latin-serif,size:16pt,weight:"bold"),
            block(width:65mm,text(b,font:latin-sans,size:16pt,weight:"bold")))).flatten()))
    v(4.6fr)
    let degree=(if phd{"Ph.D"}else{"Master"})+(if g("degree_type_en")==""{""}else{" of "+g("degree_type_en")})
    cen([A dissertation#linebreak()Submitted in partial fulfillment of the requirements#linebreak()for the #(if prof{"professional "})degree of #text(degree,font:latin-sans)#linebreak()in #text(g("major_en"),font:latin-sans)#linebreak()#(if blind{box(height:16pt)}else{[National University of Defense Technology]})],n:16pt,font:latin-serif,w:"bold")
    v(5mm);cen(g("date_en"),n:16pt,font:latin-serif,w:"bold")
    v(1fr)
  });back()
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,));back()}
    else if "declaration" in slots{leaf(slots.declaration);back()}
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:if l==2 or l>=4{face}else{sans},weight:"bold",size:(16pt,14pt,12pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l<=2{center}else{left},block(inset:(left:if l>2{2em}else{0pt}),
      above:(5pt,8pt,7pt,6pt).at(l - 1,default:6pt),below:(22pt,8pt,7pt,6pt).at(l - 1,default:6pt),sticky:true,it))
  }
  let recto()=if single{pagebreak(weak:true)}else{
    [#metadata(none)<nudt-recto-tail>]
    pagebreak(weak:true,to:"odd")
    [#metadata(none)<nudt-recto-start>]
  }
  let section(t,c,listed:true)={recto();heading(t,numbering:none,outlined:listed);c}
  let kw(t,x,sep)=if x.len()>0{
    v(2em);block({set par(first-line-indent:2em);text([#t#x.join(sep)],font:sans)})
  }
  let body=nodes(slots.body)
  show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
    #text(it.body(),font:if it.level==1 and it.element.func()==heading{sans}else{face})
    #h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(stamp(it.element.location()),..counter(page).at(it.element.location()))
  ]))
  set page(..sheet,header:header,header-ascent:1.28mm,footer:folio,footer-descent:4.78mm,numbering:none)
  if body.any(root){
    counter(page).update(1);section([目　录],outline(title:none,depth:3,indent:2em),listed:false)
    section([表 目 录],outline(title:none,target:figure.where(kind:table)),listed:false)
    section([图 目 录],outline(title:none,target:figure.where(kind:image)),listed:false)
  }
  if ("abstract" in slots or "abstract-en" in slots or "symbols" in slots){
    recto();counter(page).update(1);[#metadata(none)<nudt-abstract>]
    if "abstract" in slots{section([摘　要],{slots.abstract;kw([关键词：],meta.keywords_list,"；")})}
    if "abstract-en" in slots{
      set text(font:face,lang:"en")
      section([Abstract],{slots.at("abstract-en");kw([Key Words：],meta.keywords_en_list,"; ")})
    }
    if "symbols" in slots{section([符号使用说明],slots.symbols)}
  }
  recto();counter(page).update(1);[#metadata(none)<nudt-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{block(width:100%,inset:(bottom:5pt),{
          cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续）],n:10.5pt)
        })})
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.2pt),..h.children,
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    for x in items{
      if root(x){
        recto();reset();n+=1
        if appendix{
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A.1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[(#numbering(f,i,k))])
        x
      }
    }
  }
  series(body)
  if "acknowledgements" in slots or blind{section([致　谢],if blind{[]}else{slots.acknowledgements})}
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:0pt))
  }
  if "publications" in slots or "achievements-blind" in slots{
    section([作者在学期间取得的学术成果],if blind{slots.at("achievements-blind",default:[])}else{slots.publications})
  }
  if not blind and g("assessment")!=true{
    for (k,t) in (("public-reviews",[公开评阅信息]),("defense-committee",[答辩委员会]),("reassessment",[复核专家组])){
      if k in slots and (k!="reassessment" or g("reassessment")==true){section(t,slots.at(k))}
    }
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let k=xs.position(root)
    if k==none{series((heading(depth:1,[]),)+xs,appendix:true)}
    else{
      let last=xs.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
      let at=if last!=none and xs.at(last).func()==(context []).func(){last}else{k}
      let adjusted=xs.slice(at,k)+(xs.at(k),)+xs.slice(0,at)+xs.slice(k+1)
      series(adjusted,appendix:true)
    }
  }
}
