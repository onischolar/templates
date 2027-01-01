#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let part=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=8.7pt
  set par.line(numbering:"1",numbering-scope:"document",number-align:right,number-margin:left) if part in ("main","preview") and g("line_numbers",d:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:7pt)
  set figure.caption(separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set text(size:10pt)
  show table:set text(size:10pt)
  show figure.caption:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  let sec(t,k)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=block(width:100%,below:12pt,sticky:true,align(center,text(size:12pt,weight:"bold",meta.title)))
  let author-info()=if named{
    for a in authors{
      block(width:100%,sticky:true,strong([#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}]))
      let aff=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if aff.len()>0{block(width:100%,aff.join("; "))}
      for (lab,k) in (("Email","email"),("Postal address","address"),("Phone","phone"),("ORCID","orcid"),("Professional title","position"),("Department","department"),("City","location"),("Present address","present_address")){
        if has(a.at(k,default:"")){block([#lab: #a.at(k)])}
      }
    }
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    if corr!=none{block([Corresponding author: #corr.name #if has(corr.at("email",default:"")){[; #corr.email]}])}
  }
  let declarations()={
    let keys=(("funding",[Funding]),("conflicts",[Competing interests]),("ethics",[Ethics approval]),("consent-participate",[Consent to participate]),("consent-publication",[Consent to publish]),("data-availability",[Data availability]),("code-availability",[Code availability]),("author-contributions",[Author contributions]),("permissions",[Permissions]))
    if keys.any(k=>has(s(safe(k.first())))) or has(s("body")){
      heading(numbering:none)[Statements and Declarations]
      for (k,t) in keys{
        if has(s(safe(k))) or k=="conflicts" and named{heading(numbering:none,level:2,t);s(safe(k))}
      }
    }
  }
  let ack()={
    sec([Acknowledgments],safe("acknowledgements"))
  }
  let author-front()={
    author-info()
    if named{sec([Author note],"author-note");sec([Present address],"present-address");sec([Author biography],"biography")}
    else{sec([Present address note],"present-address-blind")}
  }
  let title-file()={
    title()
    author-front()
    if has(g("word_count")){block([Word count: #g("word_count")])}
    ack()
    declarations()
  }
  let meaningful-alt(values,title)=values.filter(a=>a not in (none,"") and a.replace(regex("[[:space:]]+")," ")!=number-text(title).replace(regex("[[:space:]]+")," ")).dedup()
  let alt-text(c)={
    if c==none{return ()}
    if c.func()==image{return if has(c.at("alt",default:none)){(c.alt,)}else{()}}
    let result=()
    for child in c.at("children",default:()){result+=alt-text(child)}
    if c.has("body"){result+=alt-text(c.body)}
    result
  }
  let alt-line(b,t)={
    let alts=meaningful-alt(alt-text(b),t)
    block(width:100%,[Alt text: #if alts.len()>0{alts.join("; ")}else{[Please add a description of this figure for readers who cannot see it.]}])
  }
  let bib()=if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:12pt)}
  let source-art(content,appendix:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((appendix:appendix,kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((appendix:appendix,kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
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
          let mark=numbering("a",counter("export-table-note").get().first())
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
    }else{
      p.body
      if p.number!=none or p.title!=none{
        block(width:100%,above:7pt,text(size:10pt,[#if p.number!=none{strong(p.number)}#if p.number!=none and p.title!=none{[ ]}#if p.title!=none{p.title}]))
      }
      if p.translated!=none{block(width:100%,text(size:10pt,p.translated))}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
      p.footnotes
    }
  })
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.at("appendix",default:false))
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{
        if kind==image{text(size:10pt,[#if x.n!=none{strong([#x.supplement #x.n])}#if x.n!=none and x.title!=none{[ ]}#if x.title!=none{x.title}])}
        else{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      }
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
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{a}else{a+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #a. #if h.body!=[Appendix]{h.body}]))
          if starts.len()==0{heading(level:1,[Appendix])}
          pieces.slice(start,stop).join()
        }
      }
    }
  }
  let manuscript-body()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let in-method=false
    let done=false
    let extra(level:2)=if has(s(safe("ai-declaration"))){heading(numbering:none,level:level,[Use of artificial intelligence]);s(safe("ai-declaration"))}
    for e in nodes{
      if e.func()==heading and e.at("depth",default:0)==1{
        if in-method and not done{extra();done=true}
        in-method=e.body in ([Methods],[Materials and methods],[Materials and Methods],[Methodology])
      }
      e
    }
    if not done{extra(level:1)}
  }
  let all-art()={source-art(manuscript-body());source-art(s("tables"));source-art(s("figures"));source-art(render-appendix())}
  let capture(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    if n!=none{block(width:100%,align(center,[#text("<<Insert ")#f.supplement #n#text(" here>>")]))}
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
  }
  let art-flow(b)={
    show figure.where(kind:image):set figure(alt:"See the separate figure file.")
    show figure.where(kind:image):capture
    show figure.where(kind:table):set figure(alt:"See the separate table file.")
    show figure.where(kind:table):capture
    show table:t=>{block(text("<<Insert Table here>>"));pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])}
    b
  }
  let inline-flow(b)={
    show figure.where(kind:image):f=>context {
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((kind:image,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
      f
    }
    b
  }
  if part=="title-page"{title-file();return}
  if part=="supplement"{title();block([Scandinavian Journal of Occupational Therapy — Supporting information]);author-front();s("supplement");bib();return}
  if part=="cover"{title();author-front();sec([Cover letter],safe("cover-letter"));sec([Review registration],safe("review-registration"));if g("article_type",d:"research")=="review"{sec([Registration details],safe("trial-registration"))};return}
  if part in ("figures","tables"){set page(numbering:none);all-art();separate-art(if part=="tables"{table}else{image});return}
  if named{title-file();pagebreak(weak:true)}else{title()}
  let abstract-parts=(("abstract-purpose",[Purpose]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusions]))
  if has(s("abstract")) or abstract-parts.any(k=>has(s(k.first()))){
    heading(numbering:none)[Abstract];s("abstract")
    for (k,l) in abstract-parts{if has(s(k)){block([#strong(l): #s(k)])}}
    if g("article_type",d:"research")!="review" and has(s(safe("trial-registration"))){block([Trial registration: #s(safe("trial-registration"))])}
    parbreak()
  }
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  if has(g("word_count")){block([Word count: #g("word_count")])}
  let end-art=g("art_placement",d:"inline")=="end" and part!="preview"
  if end-art{art-flow({manuscript-body();s("tables");s("figures")})}else{manuscript-body();s("tables");s("figures")}
  sec([Notes],"notes")
  if not named{
    ack();declarations()
  }
  if has(s("bibliography")){pagebreak(weak:true);bib()}
  if has(s("appendix")){pagebreak(weak:true);if end-art{art-flow(render-appendix())}else{render-appendix()}}
  if end-art{
    context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}
    context if query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);separate-art(image)}
  }
  sec([Additional figure captions],"figure-legends")
  if part=="preview"{sec([Supporting information],"supplement");sec([Cover letter],safe("cover-letter"));sec([Review registration],safe("review-registration"));if g("article_type",d:"research")=="review"{sec([Registration details],safe("trial-registration"))}}
  else if has(s("supplement")){block([Supporting information is supplied separately.])}
}
