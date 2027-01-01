#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let part=g("document_part",d:"main")
  let journal=(geology:"New Zealand Journal of Geology and Geophysics",botany:"New Zealand Journal of Botany",royal:"Journal of the Royal Society of New Zealand",marine:"New Zealand Journal of Marine and Freshwater Research",zoology:"New Zealand Journal of Zoology").at(g("target_journal",d:"geology"),default:"New Zealand Journal of Geology and Geophysics")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:.5in)
  set par.line(numbering:if part in ("main","preview") and g("line_numbers",d:true){"1"}else{none},numbering-scope:"document",number-clearance:9pt)
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  let sec(t,k)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=block(width:100%,below:12pt,sticky:true,align(center,strong(meta.title)))
  let author-info()=if named{
    for a in authors{
      block(width:100%,sticky:true,strong([#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}]))
      let aff=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if aff.len()>0{block(width:100%,aff.join("; "))}
      for (lab,k) in (("Email","email"),("Postal address","address"),("Phone","phone"),("ORCID","orcid"),("Professional title","position")){
        if has(a.at(k,default:"")){block([#lab: #a.at(k)])}
      }
    }
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    if corr!=none{block([Corresponding author: #corr.name #if has(corr.at("email",default:"")){[; #corr.email]}])}
  }
  let declarations()={
    sec([Acknowledgements],safe("acknowledgements"));sec([Funding statement],safe("funding"));sec([Data availability statement],safe("data-availability"));sec([Conflict of interest disclosure],safe("conflicts"));sec([Author contributions],safe("author-contributions"));sec([Data citation],safe("data-citation"));sec([Data sharing],safe("data-sharing"))
  }
  let author-front()={
    author-info()
    if named{sec([Author note],"author-note");sec([Present address],"present-address");sec([Author biography],"biography")}
    else{sec([Present address note],"present-address-blind")}
  }
  let title-file()={
    block(if g("article_type",d:"research")=="short"{[Short communication]}else{[Research article]});title();author-front();if has(g("word_count")){block([Word count: #g("word_count")])};declarations()
  }
  let bib()=if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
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
          let n=counter("export-table-note").get().first()
          let mark=("†","‡","§","¶").at(calc.rem(n - 1,4))*(calc.floor((n - 1)/4)+1)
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
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{a}else{a+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #a. #if h.body!=[Appendix]{h.body}]))
          if starts.len()==0{heading(level:1,[Appendix])}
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
  let body-with-methods()={
    let b=s("body")
    let ss=(("ethics",[Ethics approval]),("consent-participate",[Consent]),("consent-publication",[Consent for publication]),("ai-declaration",[Use of artificial intelligence]),("permissions",[Permissions]),("trial-registration",[Trial registration]))
    if not ss.any(x=>has(s(safe(x.first())))){return b}
    let bits=if has(b){b.at("children",default:(b,))}else{()}
    let methods=bits.position(x=>x.func()==heading and lower(number-text(x.body)) in ("methods","methodology","materials and methods","materials & methods","research methods","data and methods"))
    let sub()={for (k,l) in ss{if has(s(safe(k))){heading(level:2,numbering:none,l);s(safe(k));parbreak()}}}
    if methods==none{
      let at=bits.position(x=>x.func()==heading and x.at("depth",default:1)==1 and lower(number-text(x.body)) in ("results","discussion","conclusion","conclusions"))
      let i=at
      if i==none{i=bits.len()}
      bits.slice(0,i).join();heading(level:1,numbering:none,[Materials & Methods]);sub();bits.slice(i).join()
    }else{
      let dep=bits.at(methods).at("depth",default:1)
      let after=range(methods+1,bits.len()).find(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)<=dep)
      let i=if after==none{bits.len()}else{after}
      bits.slice(0,i).join();sub();bits.slice(i).join()
    }
  }
  if part=="title-page"{title-file();return}
  if part=="supplement"{title();block([#journal — Supporting information]);author-front();s("supplement");sec([Supporting captions],"supplementary-caption");bib();return}
  if part=="cover"{title();author-front();sec([Cover letter],safe("cover-letter"));return}
  if part in ("figures","tables"){set page(numbering:none);all-art();separate-art(if part=="tables"{table}else{image});return}
  title-file()
  pagebreak(weak:true)
  if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract");parbreak()}
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  art-flow({body-with-methods();sec([Conclusion],"conclusion");s("tables");s("figures")})
  sec([Notes],"notes")
  if has(s("bibliography")){pagebreak(weak:true);bib()}
  let placement=g("art_placement",d:"end")
  // Collect appendix artwork and preserve labels, while the written appendix itself follows captions.
  if part=="preview" or placement!="all-separate"{
    context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}
  }else{context if query(<export-art>).any(m=>m.value.kind==table){block([Tables are provided separately.])}}
  if part=="preview" or placement=="end"{
    context if query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);separate-art(image)}
  }else{
    context if query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figure captions];separate-art(image,legends:true)}
  }
  sec([Additional figure captions],"figure-legends")
  if has(s("appendix")){pagebreak(weak:true);art-flow(render-appendix())}
  if part=="preview"{sec([Supporting information],"supplement");sec([Supporting captions],"supplementary-caption");sec([Cover letter],safe("cover-letter"))}
  else if has(s("supplement")){block([Supporting information is supplied separately.])}
}
