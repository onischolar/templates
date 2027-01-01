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
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document") if part=="main" and g("line_numbers",d:true)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:7pt)
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  show figure.caption:c=>context{if c.kind in (table,image){[#strong([#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}]) #c.body]}else{c}}
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt)
  let sec(t,k)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=block(width:100%,below:10pt,sticky:true,align(center,strong(meta.title)))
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
    let fields=(("data-availability",[Availability of data and materials]),("conflicts",[Competing interests]),("funding",[Funding]),("author-contributions",[Authors’ contributions]),("acknowledgements",[Acknowledgements]))
    let na=str(g("not_applicable")).split(regex("\\s*;\\s*"))
    heading(numbering:none)[Declarations]
    for (k,l) in fields{
      heading(level:2,numbering:none,l)
      if has(s(safe(k))){s(safe(k));parbreak()}
      else if named and (k in na or number-text(l) in na){[Not applicable];parbreak()}
    }
    sec([Code availability],safe("code-availability"))
    sec([Authors’ information],safe("authors-information"))
  }
  let title-file()={title();author-info();if named{sec([Author note],"author-note");sec([Present address],"present-address")}else{sec([Present address note],"present-address-blind")}}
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
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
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
      let caption=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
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
          show heading.where(level:1):h=>block(width:100%,above:10pt,below:6pt,sticky:true,strong([Appendix #a. #if h.body!=[Appendix]{h.body}]))
          if starts.len()==0{heading(level:1,[Appendix])}
          pieces.slice(start,stop).join()
        }
      }
    }
  }
  let body-with-ai()={
    let b=s("body")
    let statements=(("ethics",[Ethics approval]),("consent-participate",[Consent to participate]),("consent-publication",[Consent for publication]),("ai-methods",[Use of AI tools]),("ai-declaration",[AI disclosure]),("permissions",[Permissions]),("trial-registration",[Trial registration]))
    if not statements.any(x=>has(s(safe(x.first())))){return b}
    let bits=if has(b){b.at("children",default:(b,))}else{()}
    let target=bits.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[Materials and Methods],[Materials and methods],[Methodology],[Data and Methods],[Data and methods]))
    let stop=if target==none{none}else{range(target+1,bits.len()).find(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)<=bits.at(target).at("depth",default:1))}
    let disclosure()={for (k,l) in statements{if has(s(safe(k))){heading(level:2,numbering:none,l);s(safe(k));parbreak()}}}
    if stop==none{bits.join();disclosure()}else{bits.slice(0,stop).join();disclosure();bits.slice(stop).join()}
  }
  let all-art()={source-art(s("body"));source-art(s("tables"));source-art(s("figures"));source-art(render-appendix())}
  let capture(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    if n!=none{block(width:100%,align(center,[#f.supplement #n is supplied separately.]))}
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
  }
  let flow(b)={
    if part=="main"{
      show figure.where(kind:image):set figure(alt:"Figure supplied separately.")
      show figure.where(kind:image):capture
      b
    }else{b}
  }
  if part=="title-page"{title-file();return}
  if part=="supplement"{title();block([Empirical Research in Vocational Education and Training — Additional file]);author-info();s("supplement");bib();return}
  if part=="cover"{title();author-info();sec([Cover letter],safe("cover-letter"));return}
  if part in ("figures","tables"){all-art();separate-art(if part=="tables"{table}else{image});return}
  title()
  if named{
    author-info()
    sec([Author note],"author-note")
    sec([Present address],"present-address")
  }else{sec([Present address note],"present-address-blind")}
  if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract");parbreak()}
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  flow({body-with-ai();s("tables");s("figures");render-appendix()})
  sec([Notes],"notes")
  sec([List of abbreviations],"abbreviations")
  declarations()
  bib()
  if part=="main"{context if query(<export-art>).any(m=>m.value.kind==image){heading(numbering:none)[Figure captions];separate-art(image,legends:true)}}
  sec([Figure captions],"figure-legends")
  sec([Online Resource captions],"supplementary-captions")
  if part=="preview"{sec([Online Resource], "supplement");sec([Cover letter],safe("cover-letter"))}
  else{
    if has(s("supplement")){block([Supporting information is supplied separately.])}
    if has(s(safe("cover-letter"))){block([Cover letter is supplied separately.])}
  }
}
