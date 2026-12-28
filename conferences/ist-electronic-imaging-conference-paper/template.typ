#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let mode=g("document_part",d:"full")
  let structured=mode=="structured"
  let serif=("Times New Roman",)+latin-serif
  let sans=("Arial",)+latin-sans
  let form-font=("Calibri",)+latin-sans
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let header()=context{
    if structured{
      if here().page()==1{move(dy:24.9pt,image("ist-form-header.png",width:466.5pt,alt:"Society for Imaging Science and Technology, 7003 Kilworth Lane, Springfield VA 22151; 703-642-9090; info@imaging.org"))}
      else{set text(font:form-font,size:10pt);move(dy:-19.4pt,grid(columns:(1fr,auto),[Society for Imaging Science & Technology],[EI 1,000-word Structured Abstract Form]))}
    }
  }
  let footer()=context{
    if structured and here().page()>1{align(right,text(font:form-font,size:10pt,[Page #counter(page).display() of #counter(page).final().first()]))}
  }
  set page(paper:"us-letter",margin:if structured{(top:1in,bottom:1in,x:1in)}else{(x:.75in,y:1in)},columns:if structured{1}else{2},numbering:none,header:if structured{header()},footer:if structured{footer()})
  set columns(gutter:.25in)
  set text(font:if structured{form-font}else{serif},size:if structured{11pt}else{9pt},lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:not structured,first-line-indent:if structured{0pt}else{(amount:18pt,all:true)},leading:if structured{2pt}else{1.35pt},spacing:if structured{4pt}else{1.35pt})
  set heading(numbering:none)
  show heading:it=>block(width:100%,above:if structured{9pt}else{(11pt,6pt,11pt,2pt).at(calc.min(it.level,4)-1)},below:if structured{3pt}else{0pt},sticky:true,{
    set par(justify:false,first-line-indent:0pt)
    text(font:if structured{form-font}else if it.level<=2{sans}else{serif},size:if structured or it.level==1{11pt}else{10pt},weight:"bold",style:if not structured and it.level in (2,3){"italic"}else{"normal"},it.body)
  })
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set align(left)
  show math.equation.where(block:true):set block(above:11pt,below:11pt)
  show:oni-figures
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:it=>context{
    block(width:100%,sticky:true,above:if it.kind==table{6pt}else{3pt},below:if it.kind==table{6pt}else{12pt},{
      set align(left)
      set text(font:sans,size:if it.kind==table{8pt}else{7pt},style:if it.kind==image{"italic"}else{"normal"},weight:if it.kind==table{"bold"}else{"regular"})
      set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      if it.numbering!=none{strong([#if it.kind==image{[Figure]}else{it.supplement} #it.counter.display(it.numbering)#it.separator])}
      it.body
    })
  }
  set figure(gap:6pt)
  set table(align:left+top,inset:3pt,stroke:.5pt)
  show table.cell:set text(font:sans,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
  show footnote.entry:set text(size:8pt)
  set list(indent:0pt,body-indent:.25in)
  set enum(indent:0pt,body-indent:.25in)
  let section(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  if structured{
    let field(l,b)={
      block(width:100%,above:8pt,below:3pt,sticky:true,text(weight:"bold",l))
      if has(b){block(width:100%,fill:rgb("#b3d9e3"),stroke:.5pt,inset:5pt,breakable:true,b)}
    }
    v(18.7pt)
    align(center,text(size:12pt,weight:"bold",fill:rgb("#c00000"),[EI 1,000-word Structured Abstract-first Template]))
    heading[PAPER INFORMATION]
    field([Title],meta.title)
    if named and authors.len()>0{
      let phones=g("author_phones").split(";")
      field([Authors],authors.enumerate().map(((i,a))=>[
        #str(i+1). #a.name#if units(a).len()>0{[, #units(a).join("; ")]}
        #if has(a.at("email",default:"")){[; #a.at("email",default:"")]}
        #if has(phones.at(i,default:"")){[; #phones.at(i,default:"")]}
      ]).join(linebreak()))
    }
    field([Abstract],s("abstract"))
    if meta.keywords_list.len()>0{field([Key words],meta.keywords_list.join(linebreak()))}
    heading[1,000-WORD STRUCTURED ABSTRACT]
    field([CONTEXT],[#s("context") #s("body")])
    field([OBJECTIVE(S)],s("objectives"))
    field([METHOD],s("method"))
    field([RESULTS],s("results"))
    field([NOVELTY],s("novelty"))
    s("tables");s("figures")
  }else{
    let front()={
      set par(justify:false,first-line-indent:0pt,leading:4pt,spacing:4pt)
      if has(meta.title){block(width:100%,below:11pt,sticky:true,text(size:18pt,weight:"bold",meta.title))}
      if named and authors.len()>0{
        block(width:100%,{
          set text(font:sans,size:8pt,weight:"bold",style:"italic")
          set par(leading:3pt,spacing:3pt)
          authors.map(a=>[#a.name#if units(a).len()>0{[; #units(a).join("; ")]}]).join("; ")
        })
      }
    }
    context{
      if oni-exceeds-page(front(),columns:1,share:.6){page(columns:1,front())}
      else{place(top,scope:"parent",float:true,clearance:22pt,front())}
    }
    if has(s("abstract")){
      heading(numbering:none)[Abstract]
      {set text(style:"italic");s("abstract")}
    }
    if meta.keywords_list.len()>0{block(width:100%,above:3pt,below:3pt,[Keywords: #meta.keywords_list.join(", ")])}
    section("context",[Context])
    section("objectives",[Objectives])
    section("method",[Method])
    section("results",[Results])
    section("novelty",[Novelty])
    s("body");s("tables");s("figures")
  }
  section("conclusion",[Conclusion])
  if named{section("acknowledgements",[Acknowledgments]);section("funding",[Funding])}
  section(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  section(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  section(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  section(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  section(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=mat.at("children",default:(mat,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:11pt,below:3pt,sticky:true,text(font:sans,size:11pt,weight:"bold",[Appendix #letter. #it.body]))
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
  section("supplementary",[Supplementary material])
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:3pt,entry-spacing:3pt,hanging-indent:.25in)}else{s("bib_manual")}
  }
  if named and has(s("author-bio")){
    heading(numbering:none)[Author Biography]
    if structured{text(style:"italic",[The author biography belongs in the proceedings paper. Choose Export file → Full paper to view it.])}
    else{set text(size:8pt,style:"italic");set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:6pt);s("author-bio")}
  }
}
