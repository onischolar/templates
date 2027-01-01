#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(x:.5in))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let accepted=mode=="accepted"
  let authors=if named{meta.authors}else{()}
  set document(title:g("title"),author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:12pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:16pt,below:7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3).or(heading.where(level:4)):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show raw.where(block:true):oni-raw-block
  let sect(label,k)=if available(k){heading(numbering:none,label);s(k);parbreak()}
  let title-block(t:g("title"))=if has(t){block(width:100%,below:12pt,sticky:true,strong(t))}
  let affiliations(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let identity()={
    if not named{return}
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=affiliations(a)
      if has(units){block(units)}
      for field in (a.at("location",default:""),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:"")){
        if has(field){block(field)}
      }
    }
    sect("Author note","author-note")
  }
  let declarations()={
    if named{
      sect("Acknowledgments","acknowledgements")
      sect("Funding","funding")
      sect("Disclosure statement","conflicts")
      sect("Ethics","ethics")
      sect("Data availability","data-availability")
    }else{
      sect("Disclosure statement","conflicts-blind")
      sect("Ethics","ethics-blind")
      sect("Data availability","data-availability-blind")
    }
  }
  let body-with-ai()={
    let b=s("body")
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    if not available(key){return b}
    let bits=if has(b){b.at("children",default:(b,))}else{()}
    let method=bits.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Methodology]))
    let stop=if method==none{none}else{range(method+1,bits.len()).find(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)}
    if stop==none{bits.join();heading(level:if method==none{1}else{2},numbering:none)[Use of generative AI];s(key);parbreak()}
    else{bits.slice(0,stop).join();heading(level:2,numbering:none)[Use of generative AI];s(key);parbreak();bits.slice(stop).join()}
  }
  let note-counter=counter("tpg-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    note-counter.step()
    context{
      let n=note-counter.get().first()
      [#metadata((n:n,body:f.body))<tpg-note>#link(label("tpg-"+str(n)),super(str(n)))]
    }
  }
  let notes(explicit:true)=context{
    let items=query(<tpg-note>).map(v=>v.value)
    if items.len()>0 or (explicit and available("endnotes")){
      heading(numbering:none)[Endnotes]
      for e in items{block(width:100%,[#metadata(none)#label("tpg-"+str(e.n))#super(str(e.n)) #e.body])}
      if explicit and available("endnotes"){s("endnotes")}
    }
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    heading(numbering:none)[Appendix]
    {
      set heading(numbering:"A.1",supplement:[Appendix])
      counter(heading).update(0)
      s("appendix")
    }
  }
  let content()={body-with-ai();sect("Tables","tables");sect("Figures","figures")}
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<tpg-art>])
        if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n is supplied separately.])}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<tpg-art>])}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let deferred(kind,captions:false)=context{
    let entries=query(<tpg-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions and (entries.len()>0 or available("figure-legends")){heading(numbering:none)[Figure captions]}
    for (i,r) in entries.enumerate(){
      if not captions and i>0{pagebreak(weak:true)}
      let cap=if r.n!=none{block(width:100%,sticky:kind==table,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table or captions{cap}
      if not captions{
        if kind==table{r.body}
        else{oni-figure(r.body,kind:image,caption:none)}
      }
      if kind==image and not captions{cap}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      r.footnotes
    }
    if captions and available("figure-legends"){s("figure-legends")}
  }
  if mode=="title"{title-block();identity();if named{declarations()}}
  else if mode=="cover"{title-block(t:[Cover letter]);title-block();identity();if named{s("cover-letter")}}
  else if mode=="supplement"{title-block(t:[Supplementary material]);title-block();identity();s("supplement");refs();notes(explicit:false)}
  else if mode in ("figures","tables"){
    capture({content();appendix()},source-only:true)
    deferred(if mode=="figures"{image}else{table})
    notes(explicit:false)
  }else{
    title-block()
    identity()
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,above:5pt,[Keywords: #emph(meta.keywords_list.sorted(key:lower).join(", "))])}
    if accepted{capture(content())}else{content()}
    declarations()
    notes()
    refs()
    if named and (accepted or mode=="complete"){sect("Author biography","biography")}
    else if named and available("biography"){[Author biography accompanies the accepted manuscript.]}
    if accepted{deferred(image,captions:true);capture(appendix())}else{sect("Figure captions","figure-legends");appendix()}
    if mode=="complete"{sect("Supplementary material","supplement");if named{sect("Cover letter","cover-letter")}}
    else{
      if available("supplement"){[Supplementary material is supplied in a separate file.]}
      if named and available("cover-letter"){[The cover letter accompanies the manuscript separately.]}
    }
  }
}
