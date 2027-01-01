#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(x:2em))
  show quote.where(block:true):set text(style:"italic")
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let part=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2cm,numbering:"1",number-align:bottom+right)
  set text(font:("Arial",..latin-sans),size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=11pt * .725
  set par(leading:lead,spacing:11pt + lead,justify:true)
  let l(en,fr)=en
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:14pt,style:"italic")
  show heading:set par(first-line-indent:0pt,justify:true)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(weight:"bold",style:"normal")
  show heading.where(level:4):h=>block(width:100%,above:12pt,below:6pt,sticky:true,text(size:12pt,weight:"regular",underline(h.body)))
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:7pt)
  show figure.where(kind:table):set figure(supplement:l([Table],[Tableau]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  let sec(t,k)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=block(width:100%,below:12pt,sticky:true,align(center,strong(meta.title)))
  let author-info()=if named{
    for a in authors{
      block(width:100%,sticky:true,strong([#a.name#if a.at("corresponding",default:false){[ (#l([Corresponding author],[Auteur correspondant]))]}]))
      let aff=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if aff.len()>0{block(width:100%,aff.join("; "))}
      for (lab,k) in (("Email","email"),("Postal address","address"),("Phone","phone"),("ORCID","orcid"),("Professional title","position")){
        if has(a.at(k,default:"")){block([#lab: #a.at(k)])}
      }
    }
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    if corr!=none{block([#l([Corresponding author],[Auteur correspondant]): #corr.name #if has(corr.at("email",default:"")){[; #corr.email]}])}
  }
  let bib()=if has(s("bibliography")){heading(numbering:none,l([References],[Références]));render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
  let source-art(content,appendix:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((appendix:appendix,kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((appendix:appendix,kind:table,n:none,supplement:l([Table],[Tableau]),body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=str(counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.at("appendix",default:false))
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix()={
    if has(s("appendix")){
      let ap=s("appendix")
      let pieces=ap.at("children",default:(ap,))
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,starts.len())){
        let a=numbering("A",i+1)
        let start=if i==0{0}else{starts.at(i)}
        let stop=starts.at(i+1,default:pieces.len())
        {
          set heading(supplement:l([Appendix],[Annexe]),numbering:(..n)=>if n.pos().len()==1{a}else{a+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([#l([Appendix],[Annexe]) #a. #if h.body!=l([Appendix],[Annexe]){h.body}]))
          if starts.len()==0{heading(level:1,l([Appendix],[Annexe]))}
          pieces.slice(start,stop).join()
        }
      }
    }
  }
  let all-art()={source-art(s("body"));source-art(s("tables"));source-art(s("figures"));source-art(render-appendix())}
  let capture(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    if n!=none{block(width:100%,align(center,[#f.supplement #n #l([is placed after the references.],[figure après les légendes.])]))}
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
  }
  let art-flow(b)={
    show figure.where(kind:image):set figure(alt:"Figure is placed after the references.")
    show figure.where(kind:image):capture
    show figure.where(kind:table):set figure(alt:"Table is placed after the references.")
    show figure.where(kind:table):capture
    show table:t=>{block(l([Table is placed after the references.],[Le tableau figure après les légendes.]));pdf.artifact([#metadata((kind:table,n:none,supplement:l([Table],[Tableau]),body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])}
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>]);[ (#f.body)]}
    b
  }
  let front()={
    title()
    block((research:[Research Article],review:[Review Article],letter:[Research Letter]).at(g("article_type",d:"research"),default:[Research Article]))
    author-info()
    if named{sec([Author note],"author-note");sec([Current affiliation],"present-address")}
  }
  let title-file()={
    front()
    if named and has(g("sdg")){block([#strong([SDGs:]) #g("sdg")])}
    if named and g("data_status",d:"unselected")!="unselected" and has(g("data_status")){block([#strong([Data availability:]) #g("data_status")])}
    sec([Data availability],safe("data-availability"))
    sec([Potential conflicts of interest],safe("conflicts"))
    if part in ("title-page","preview") and meta.keywords_list.len()>0{block([#strong([Keywords:]) #meta.keywords_list.join("; ")])}
  }
  let contributors()={
    title()
    sec([Authors’ contributions],safe("author-contributions"))
    if named{sec([Contributors],"contributors")}
    sec([Acknowledgements],safe("acknowledgements"))
    sec([Funding],safe("funding"))
  }
  let methods-notes()={
    let subsec(t,k)=if has(s(k)){heading(level:2,numbering:none,t);s(k);parbreak()}
    subsec([Ethical approval],safe("ethics"))
    subsec([Consent],safe("consent-participate"))
    subsec([Declaration of AI use],safe("ai-declaration"))
    subsec([Permissions],safe("permissions"))
  }
  let body-with-methods()={
    let body=s("body")
    if not has(body){return}
    let pieces=body.at("children",default:(body,))
    let methods=pieces.position(x=>x.func()==heading and lower(number-text(x.body)) in ("methods","methodology","materials and methods","research methods"))
    if methods==none {
      body
      if (safe("ethics"),safe("consent-participate"),safe("ai-declaration"),safe("permissions")).any(k=>has(s(k))){heading(numbering:none,[Methods]);methods-notes()}
    }else{
      let depth=pieces.at(methods).at("depth",default:1)
      let rest=pieces.slice(methods+1).position(x=>x.func()==heading and x.at("depth",default:1)<=depth)
      let end=if rest==none{pieces.len()}else{methods+1+rest}
      pieces.slice(0,end).join();methods-notes();pieces.slice(end).join()
    }
  }
  if part=="title-page"{title-file();return}
  if part=="contributors"{contributors();return}
  if part=="cover"{front();sec([Cover letter],safe("cover-letter"));sec([Potential conflicts of interest],safe("conflicts"));if named{sec([Suggested reviewers],"reviewer-suggestions");sec([Opposed reviewers],"reviewer-opposition")};return}
  if part=="response"{title();sec([Response to reviewers],"response-to-reviewers");return}
  if part=="supplement"{
    title();if named{author-info()}
    heading(numbering:none,[Supplementary material])
    set figure(numbering:"S1")
    s("supplement")
    if has(s("supplement-references")) or has(s("bibliography")){
      heading(numbering:none,[References]);s("supplement-references")
      if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
    }
    return
  }
  if part in ("figures","tables"){all-art();separate-art(if part=="tables"{table}else{image});return}
  if part=="preview"{title-file();pagebreak(weak:true)}
  else if named{title-file()}
  if not named and part=="preview"{title()}
  sec([Abstract],"abstract")
  sec([Significance],"significance")
  if meta.keywords_list.len()>0{block([#strong([Keywords:]) #meta.keywords_list.join("; ")])}
  art-flow({body-with-methods();s("tables");s("figures")})
  if has(s("notes")){heading(numbering:none,[Additional notes]);s("notes")}
  if has(s("appendix")){art-flow(render-appendix())}
  if has(s("bibliography")){pagebreak(weak:true);bib()}
  context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}
  sec([Additional table captions],"table-legends")
  context if query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);separate-art(image)}
  sec([Additional figure captions],"figure-legends")
  if part=="preview"{
    pagebreak(weak:true);contributors()
    if has(s("supplement")){pagebreak(weak:true);sec([Supplementary material],"supplement");sec([Supplementary references],"supplement-references")}
    sec([Cover letter],safe("cover-letter"));if named{sec([Suggested reviewers],"reviewer-suggestions");sec([Opposed reviewers],"reviewer-opposition")}
    sec([Response to reviewers],"response-to-reviewers")
    if named and has(g("ai_disclosure_form")){heading(numbering:none,[AI disclosure notes]);g("ai_disclosure_form")}
  }else if has(s("supplement")){block([Supplementary material is submitted separately.])}
}
