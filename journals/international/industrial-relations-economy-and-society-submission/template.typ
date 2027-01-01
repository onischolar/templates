#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:2em))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let part=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt)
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
    for (k,t) in (("conflicts",[Conflict of interest]),("ethics",[Ethics approval]),("consent-participate",[Consent]),("permissions",[Permissions]),("data-availability",[Data availability]),("trial-registration",[Trial registration])){sec(t,safe(k))}
  }
  let ack()={
    if has(s(safe("acknowledgements"))) or has(s(safe("funding"))){
      heading(numbering:none)[Acknowledgments]
      s(safe("acknowledgements"))
      if has(s(safe("funding"))){parbreak();block([Funding: #s(safe("funding"))])}
    }
  }
  let title-file()={
    title()
    if named{
      author-info();sec([Author note],"author-note");declarations()
      v(1fr)
      ack()
      if has(s("present-address")){block([Present address#footnote(s("present-address"))])}
    }
  }
  let bib()=if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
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
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<ir-note>).any(m=>m.value.origin==f.note.location()){f}}
  let table-body(body,note:none)=context {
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
    if note!=none{block(width:100%,above:4pt,note)}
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
      table-body(p.body,note:p.note)
      if not p.above{v(6pt,weak:true);p.captions}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.at("appendix",default:false))
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body,note:x.note)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if kind!=table and x.note!=none{block(x.note)}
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
  let nc=counter("ir-endnote")
  set footnote.entry(separator:none)
  let note-flow(b)={
    show footnote:f=>context {
      nc.step()
      context {
        let i=nc.get().first()
        [#metadata((index:i,body:f.body,origin:f.location()))<ir-note>#link(label("ir-note-"+str(i)),super(str(i)))]
      }
    }
    b
  }
  let endnotes()=context{
    let entries=query(<ir-note>).map(x=>x.value)
    if entries.len()>0 or has(s("notes")){
      pagebreak(weak:true)
      heading(numbering:none)[Notes]
      for e in entries{block(width:100%,[#metadata(none)#label("ir-note-"+str(e.index))#super(str(e.index)) #e.body])}
      s("notes")
    }
  }
  let body-with-ai()={
    let b=s("body")
    let ai=safe("ai-methods")
    let generic=safe("ai-declaration")
    if not has(s(ai)) and not has(s(generic)){return b}
    let bits=if has(b){b.at("children",default:(b,))}else{()}
    let target=bits.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[Materials and Methods],[Materials and methods],[Methodology],[Data and Methods],[Data and methods]))
    let stop=if target==none{none}else{range(target+1,bits.len()).find(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)<=bits.at(target).at("depth",default:1))}
    let disclosure()={heading(level:2,numbering:none)[Use of generative AI];s(ai);s(generic);parbreak()}
    if stop==none{bits.join();disclosure()}else{bits.slice(0,stop).join();disclosure();bits.slice(stop).join()}
  }
  let all-art()={source-art(s("body"));source-art(s("tables"));source-art(s("figures"))}
  let capture(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    if n!=none{block(width:100%,align(center,if part=="main" and f.kind==table{[#f.supplement #n follows the references.]}else{[#f.supplement #n is supplied separately.]}))}
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
  }
  let capture-tables(b)={
    if part in ("main","revision"){
      show figure.where(kind:table):set figure(alt:"Table supplied separately.")
      show figure.where(kind:table):capture
      show table:t=>{block([Table supplied separately.]);pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])}
      b
    }else{b}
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
  let art-flow(b)={
    if part=="revision"{
      show figure.where(kind:image):set figure(alt:"Figure supplied separately.")
      show figure.where(kind:image):capture
      capture-tables(b)
    }else{inline-flow(capture-tables(b))}
  }
  if part=="title-page"{set page(numbering:none);title-file();return}
  if part=="supplement"{title();block([Industrial Relations: A Journal of Economy and Society — Supporting information]);author-info();s("supplement");bib();return}
  if part=="appendix"{title();author-info();all-art();note-flow(render-appendix());bib();endnotes();return}
  if part in ("figures","tables"){set page(numbering:none);all-art();separate-art(if part=="tables"{table}else{image});return}
  if part=="preview"{title-file();pagebreak(weak:true)}
  title()
  if named and part!="preview"{author-info();sec([Author note],"author-note");if has(s("present-address")){block([Present address#footnote(s("present-address"))])}}
  if not named{sec([Present address note],"present-address-blind")}
  if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract");parbreak()}
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  sec([Practitioner Points],"practitioner-points")
  let flow(b)=if part=="preview"{inline-flow(b)}else{art-flow(b)}
  note-flow(flow({body-with-ai();s("tables");s("figures")}))
  if part!="preview" or not named{declarations();ack()}
  bib()
  if part!="preview"{endnotes()}
  if part=="main"{context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}}
  if has(s("appendix")){
    if part=="preview"{pagebreak(weak:true);note-flow(inline-flow(render-appendix()))}
    else{source-art(render-appendix(),appendix:true);block([Appendices are supplied separately.])}
  }
  if part=="preview"{endnotes()}
  context if query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figure legends];separate-art(image,legends:true)}
  if part=="preview"{sec([Supporting information],"supplement")}
  else if has(s("supplement")){block([Supporting information is supplied separately.])}
}
