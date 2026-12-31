#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let mode=meta.at("document_part",default:"main")
  let a=if meta.is_blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[],[ ],"")
  let part(k,h,required:false)=if has(k) or required{
    heading(numbering:none,outlined:false,h)
    if has(k){s(k);parbreak()}
  }
  let name(u)=if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}
  let units(x)=x.at("affiliation_list",default:()).map(name).filter(v=>v!="").dedup()
  let aff=a.map(units).flatten().dedup()
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1")
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading:set block(above:13pt,below:7pt,sticky:true)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if meta.at("line_numbers",default:false) and mode in ("main","complete")
  show selector(figure).or(raw).or(footnote.entry):set par.line(numbering:none)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(justify:false)
  show figure:set block(above:12pt,below:12pt)
  show table.cell:set par(leading:15.6pt,spacing:0pt,first-line-indent:0pt)
  set table(stroke:(x,y)=>if y==0{(top:0.8pt,bottom:0.5pt)}else{none},inset:(x:4pt,y:4pt),align:left+top)
  let title()={
    block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if units(x).len()>0{super(units(x).map(u=>str(aff.position(v=>v==u)+1)).join(","))}#if x.at("corresponding",default:false){super("*")}]).join(", "))
      for (i,u) in aff.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for x in a.filter(x=>x.at("corresponding",default:false)){
        if x.at("email",default:"")!=""{block(width:100%,[Corresponding author: #x.name, #x.email])}
      }
    }
    if meta.at("running_title",default:"")!=""{[Running title: #meta.running_title];parbreak()}
    if not meta.is_blind{
      for x in a {
        if x.at("orcid",default:"")!=""{[#x.name: #x.orcid];parbreak()}
        if x.at("present_address",default:"")!=""{[Current affiliation (#x.name): #x.present_address];parbreak()}
      }
      if meta.at("corresponding_title",default:"")!=""{[Academic title: #meta.corresponding_title];parbreak()}
      if meta.at("corresponding_address",default:"")!=""{[Correspondence address: #meta.corresponding_address];parbreak()}
      if has("author-note"){s("author-note");parbreak()}
    }
    if meta.at("word_count",default:"")!=""{[Word count: #meta.word_count];parbreak()}
    if mode in ("main","complete"){context{
      let records=query(<prism-art>).map(x=>x.value)
      [Tables: #records.filter(x=>x.kind==table).len(); Figures: #records.filter(x=>x.kind==image).len().]
      parbreak()
    }}
    [Supplementary material: #if has("supplementary"){"Yes"}else{"No"}.];parbreak()
  }
  let bib()=if has("bibliography") or has("bib_manual"){
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)): f=>context{
      let raw=oni-parts(f)
      let p=if raw==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:none)}else{raw}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<prism-art>])
      if not source-only{block(width:100%,if f.kind==table{[Table #n appears at the end of the manuscript.]}else{[Figure #n is supplied separately.]})}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:[]))<prism-art>#if not source-only{block(width:100%,[Unnumbered table appears at the end of the manuscript.])}])
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,translated:none,note:none,footnotes:[]))<prism-art>#if not source-only{block(width:100%,[Figure artwork is supplied separately.])}])
    if source-only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context{if not query(<hidden-note>).any(m=>m.value==e.note.location()) and not query(<dg-table-note-source>).any(m=>m.value==e.note.location()) and not query(<rns-body-note>).any(m=>m.value==e.note.location()){e}}
  let notes-of(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else{c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  let table-notes(body,note:none)={
    let notes=notes-of(body)
    {
      counter("dg-table-notes").update(0)
      show footnote:f=>{
        counter("dg-table-notes").step()
        context{[#super(numbering("a",counter("dg-table-notes").get().first()))#metadata(f.location())<dg-table-note-source>]}
      }
      body
    }
    if notes.len()>0 {counter(footnote).update(n=>calc.max(0,n - notes.len()))}
    if note!=none{block(above:5pt,note)}
    for (i,n) in notes.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #n])}
  }
  let deferred(k,legends:false)=context{
    let items=query(<prism-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and items.len()>0{heading(numbering:none)[Figure captions]}
    for x in items{
      if not legends{pagebreak(weak:true)}
      let cap=if x.title!=none or x.n!=none{block(width:100%,sticky:k==table,below:5pt,[#strong[#x.supplement #x.n.] #x.title])}
      if k==table{cap;table-notes(x.body,note:x.note)}else{if not legends{align(center,x.body)};cap}
      if x.translated!=none{x.translated}
      if k!=table and x.note!=none{x.note}
      x.footnotes
    }
  }

  let front()={
    if has("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{[Keywords: #meta.keywords_list.join("; ")];parbreak()}
  }
  let safe(k)=if meta.is_blind{k+"-blind"}else{k}
  let body-content()={show footnote:f=>context{[#metadata(f.location())<rns-body-note> (#f.body)]};s("body")}
  let declarations()={
    heading(numbering:none)[Ethical and Legal Declarations]
    part(safe("research-ethics"),"Research ethics",required:true)
    part(safe("informed-consent"),"Informed consent",required:true)
    if not meta.is_blind{part("author-contributions","Author contributions",required:true)}
    part(safe("ai-disclosure"),"Use of large language models, AI and machine learning tools",required:true)
    heading(numbering:none)[Conflict of interest]
    if has(safe("competing-interests")){s(safe("competing-interests"))}else if not meta.is_blind and meta.at("no_conflict",default:false){[The authors state no conflict of interest.]};parbreak()
    if not meta.is_blind{
      heading(numbering:none)[Research funding]
      if has("funding"){s("funding")}else if meta.at("no_funding",default:false){[None declared.]};parbreak()
      part("acknowledgements","Acknowledgments")
    }
    part(safe("data-availability"),"Data availability statement",required:true)
    part(safe("trial-registration"),"Clinical trial registration")
  }
  let appendix()={
    if has("appendix"){
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      set figure(numbering:"A.1")
      heading(numbering:none)[Appendix]
      s("appendix")
    }
  }
  let manuscript()={
    front();body-content()
    part("abbreviations","Abbreviations")
    s("tables");s("figures");appendix()
  }
  if mode=="cover-letter"{if not meta.is_blind{title();heading(numbering:none)[Cover letter];s("cover-letter")}}
  else if mode=="declarations"{title();declarations()}
  else if mode=="response"{if not meta.is_blind{title();part("reviewer-response","Response to reviewers")}}
  else if mode=="supplement"{title();set figure(numbering:"S1");part("supplementary","Supplementary material");bib()}
  else if mode in ("figures","tables","captions"){
    capture(manuscript(),source-only:true)
    deferred(if mode=="tables"{table}else{image},legends:mode=="captions")
    if mode=="captions"{part("figure-legends","Figure legends")}
  }else{
    title()
    capture(manuscript())
    if mode=="complete"{declarations()}else if ("acknowledgements","research-ethics","author-contributions","funding","data-availability","competing-interests","ai-disclosure").any(has){block([Ethical and legal declarations are supplied separately.])}
    bib()
    deferred(table)
    deferred(image,legends:mode!="complete")
    part("figure-legends","Figure legends")
    if mode=="complete"{
      if not meta.is_blind{part("cover-letter","Cover letter");part("reviewer-response","Response to reviewers")}
      if has("supplementary"){pagebreak(weak:true);set figure(numbering:"S1");part("supplementary","Supplementary material")}
    }else if has("supplementary"){
      [Supplementary material is supplied separately.]
    }
  }
}
