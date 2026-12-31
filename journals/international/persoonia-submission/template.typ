#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let filled(x)=x not in (none,"",[],[ ],())
  let mode=g("document_mode",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let priv(k)=s(if named{k}else{k+"-blind"})
  let is-main=mode=="main"
  let is-display=mode=="tables"
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:20.3mm,numbering:"1",number-align:top+right)
  set text(lang:"en",region:"GB",font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:1.8pt,spacing:1.8pt,first-line-indent:(amount:5mm,all:false),justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:13.8pt,below:13.8pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,sticky:true,upper(h.body))
  show heading.where(level:2):set text(style:"normal",weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set block(below:1.8pt)
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set block(below:1.8pt)
  show heading.where(level:5):set text(style:"normal",weight:"regular")
  show heading.where(level:6):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show:oni-figures
  set table(inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  let part(k,title,body:auto)= {
    let c=if body==auto{s(k)}else{body}
    if filled(c){
      let kids=c.fields().at("children",default:(c,))
      if not kids.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:none,title)}
      c
      parbreak()
    }
  }
  let row(label,body)=if filled(body){block(width:100%,above:12pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false)
    [*#label* #body]
  })}
  let units(a)=a.at("affiliation_list",default:()).map(u=>{let e=u.at("name_en",default:"");if filled(e){e}else{u.at("name",default:"")}}).filter(filled).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  if contacts.len()==0{contacts=authors.filter(a=>filled(a.at("email",default:"")))}
  let orcid(a)=a.at("orcid",default:"")
  let title-block()={
    if filled(meta.title){
      block(width:100%,below:12pt,sticky:true,{
        set par(first-line-indent:0pt,justify:false)
        strong(meta.title)
      })
    }
    if named and authors.len()>0{
      block(width:100%,below:12pt,{
        set par(first-line-indent:0pt,justify:false)
        authors.map(a=>[
          #a.name
          #super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")+if a in contacts{"*"}else{""})
          #if filled(orcid(a)){[ #orcid(a)]}
        ]).join([, ])
      })
      if orgs.len()>0{
        block(width:100%,below:12pt,{
          set par(first-line-indent:0pt,justify:false)
          for (i,u) in orgs.enumerate(){if i>0{linebreak()};[#super(str(i+1))#u]}
        })
      }
      if contacts.len()>0{
        block(width:100%,above:12pt,[\*Corresponding author#if contacts.len()>1{[s]}: #contacts.map(a=>[#a.name#if filled(a.at("email",default:"")){[, #a.email]}]).join([; ])])
      }
    }
  }
  let art-data(f,source-only:false)=context{
    let p=oni-parts(f)
    if p==none{if not source-only{f};return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<sim-item>])
    if not source-only{block(width:100%,above:6pt,below:6pt)[#f.supplement #n is supplied separately.]}
  }
  let raw-table(t,source-only:false)=pdf.artifact([
    #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<sim-item>
    #if not source-only{block(above:6pt)[Unnumbered table is supplied separately.]}
  ])
  let arts(kind:none,legend:false)=context{
    let items=query(<sim-item>).map(m=>m.value).filter(x=>kind==none or x.kind==kind)
    if items.len()==0{return}
    set par(first-line-indent:0pt)
    if legend{heading(numbering:none)[Legends to included figures and tables]}
    for (i,p) in items.enumerate(){
      if not legend and i>0{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:12pt,below:5pt,sticky:not legend,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if legend{cap}else if p.kind==table{cap;p.body}else{p.body;cap}
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let source-tables()={
    set footnote.entry(separator:none)
    pdf.artifact({
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):_=>[]
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<sim-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if f.kind==table{art-data(f,source-only:true)}
      show table:t=>raw-table(t,source-only:true)
      for k in ("abstract","taxonomic-novelties","introduction","methods","results","body","taxonomy","discussion","tables","appendix","supporting-information"){s(k)}
    })
    arts(kind:table)
  }
  show footnote.entry:e=>context if not is-display or not query(<sim-note>).any(m=>m.value==e.note.location()){e}
  show figure.where(kind:image).or(figure.where(kind:table)):set figure(alt:"Display supplied separately.") if is-main
  show figure.where(kind:image).or(figure.where(kind:table)):f=>if is-main{art-data(f)}else{f}
  show table:t=>if is-main{raw-table(t)}else{t}
  let refs()=if filled(s("bibliography")) or filled(s("bib_manual")){
    heading(numbering:none)[References]
    if filled(s("bibliography")){render-bib(slots.bibliography,size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:10mm)}else{s("bib_manual")}
  }
  if mode=="cover"{
    title-block()
    part("cover-letter","Cover letter")
    if named{part("competing-interests","Declaration on conflict of interest",body:if g("conflict_status")=="none"{[The authors declare that there is no conflict of interest.]}else{priv("competing-interests")})}
  }else if mode=="supplement"{
    if filled(meta.title){strong(meta.title)}
    part("supplementary-legends","Supplementary material")
    part("appendix","Appendix")
    part("supporting-information","Supporting information")
  }else if is-display{source-tables()}
  else{
    title-block()
    row("Abstract:",s("abstract"))
    if meta.keywords_list.len()>0{row("Key words:",meta.keywords_list.sorted(key:x=>lower(x)).join(", "))}
    if filled(s("taxonomic-novelties")){row("Taxonomic novelties:",s("taxonomic-novelties"))}
    row("Running title for top of page:",g("running_title"))
    part("introduction","Introduction")
    part("methods","Materials and methods")
    part("results","Results")
    s("body")
    part("taxonomy","Taxonomy")
    part("discussion","Discussion")
    if named{part("acknowledgements","Acknowledgements")}
    part("data-availability","Data availability",body:priv("data-availability"))
    
    part("author-contributions","Author contributions",body:priv("author-contributions"))
    block(width:100%,above:13.8pt,below:13.8pt,{
      strong[Declaration on conflict of interest]
      let v=if g("conflict_status")=="none"{[The authors declare that there is no conflict of interest.]}else{priv("competing-interests")}
      if filled(v){parbreak();v}
    })
    refs()
    part("supplementary-legends","Supplementary material")
    if is-main{
      if filled(s("appendix")) or filled(s("supporting-information")){
        block(above:12pt)[Additional supplementary material is supplied separately.]
      }
      s("figures")
      s("tables")
      arts(legend:true)
      part("figure-legends","Additional legends")
    }else{
      part("figures","Figures")
      part("tables","Tables")
      part("figure-legends","Additional legends")
      part("appendix","Appendix")
      part("supporting-information","Supporting information")
    }
  }
}
