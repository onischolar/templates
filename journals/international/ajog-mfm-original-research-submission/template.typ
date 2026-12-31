#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode",d:"manuscript")
  let complete=mode=="review-copy"
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let a-name(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}
  let units(a)=a.at("affiliation_list",default:()).map(a-name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true) and mode=="manuscript"
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:20pt,below:12pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:5pt,spacing:5pt)
  let field(label,v,level:1)=if has(v){heading(level:level,label);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let safe(a,b)=if named {s(a)}else{s(b)}
  let title()=if has(meta.title){block(width:100%,sticky:true,below:10pt,text(size:14pt,weight:"bold",meta.title))}
  let named-page()={
    title()
    if named {
      let degrees=str(g("author_degrees")).split(";")
      for (i,a) in authors.enumerate(){
        [#a.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        pair([Corresponding author],a.name);pair([Email],a.at("email",default:""));pair([Address],a.at("address",default:""))
      }
      pair([Correspondence address],g("correspondence_address"));field([Correspondence],s("correspondence"))
      pair([Main text word count],g("word_count"));pair([Abstract word count],g("abstract_word_count"))
      field([Previous presentation],s("prior-presentation"))
      field([Acknowledgments],s("acknowledgements"))
      field([Funding],s("funding"))
      field([Declaration of competing interests],s("competing-interests"))
      field([Author contributions],(s("author-contributions"),s("credit")).filter(has).join([#parbreak()]))
    }
  }
  let front()={
    pair([Condensation],g("tweetable_statement"))
    pair([Short title],g("short_title"))
    if ("ajog-why","ajog-findings","ajog-adds").any(k=>has(s(k))){
      heading[AJOG at a Glance]
      for (l,k) in (([A. Why was this study conducted?],"ajog-why"),([B. What are the key findings?],"ajog-findings"),([C. What does this study add to what is already known?],"ajog-adds")){
        if has(s(k)){strong(l);parbreak();s(k);parbreak()}
      }
    }
    let ap=(([Background],"abstract-background"),([Objective(s)],"abstract-objective"),([Study Design],"abstract-study-design"),([Results],"abstract-results"),([Conclusion(s)],"abstract-conclusion"))
    if has(s("abstract")) or ap.any(x=>has(s(x.last()))){
      heading[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (l,k) in ap{pair(l,s(k))}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let commentparts=(([Principal Findings],"principal-findings"),([Results],"context-of-results"),([Clinical Implications],"clinical-implications"),([Research Implications],"research-implications"),([Strengths and Limitations],"strengths-limitations"),([Conclusions],"conclusions"))
  let methodextras()={
    field([Ethical approval],safe("ethics","ethics-blind"),level:2)
    field([Informed consent],safe("consent","consent-blind"),level:2)
    pair([Clinical trial registration],g("trial_registration"))
    field([Reporting guideline],s("reporting-guideline"),level:2)
    field([Data sharing statement],safe("data-availability","data-availability-blind"),level:2)
  }
  let commentextras(existing:())={
    for (l,k) in commentparts{if not existing.any(x=>x==l){field(l,s(k),level:2)}}
  }
  let body()={
    let defs=(([Introduction],"introduction",([Introduction],[INTRODUCTION])),([Materials and Methods],"methods",([Methods],[Materials and Methods],[Materials and methods],[METHODS])),([Results],"results",([Results],[RESULTS])),([Comment],"discussion",([Comment],[Discussion],[Structured Discussion],[DISCUSSION])))
    let doc=s("body")
    let parts=if has(doc){doc.at("children",default:(doc,))}else{()}
    let which(el)=if el.func()==heading and el.depth==1{defs.position(d=>el.body in d.at(2))}else{none}
    let indices=defs.map(d=>parts.position(el=>el.func()==heading and el.depth==1 and el.body in d.at(2)))
    let emit(i)={
      let (l,k,_)=defs.at(i)
      let extra=if i==1{("ethics","ethics-blind","consent","consent-blind","reporting-guideline","data-availability","data-availability-blind").any(k=>has(s(k))) or has(g("trial_registration"))}else if i==3{commentparts.any(x=>has(s(x.last())))}else{false}
      if has(s(k)) or extra{
        heading(l)
        if has(s(k)){s(k);parbreak()}
        if i==1{methodextras()}
        if i==3{commentextras()}
      }
    }
    let handled=()
    if not indices.any(x=>x!=none){
      emit(0);emit(1)
      if has(doc){doc;parbreak()}
      emit(2);emit(3)
    }else{
      let current=none
      let seen-comment=()
      for (j,el) in parts.enumerate(){
        let i=which(el)
        if i!=none{
          if current==1{methodextras()}
          if current==3{commentextras(existing:seen-comment)}
          for n in range(i){if indices.at(n)==none and n not in handled{emit(n);handled.push(n)}}
          el
          if i not in handled and has(s(defs.at(i).at(1))){s(defs.at(i).at(1));parbreak()}
          if i not in handled{handled.push(i)}
          current=i
        }else{
          el
          if current==3 and el.func()==heading and el.depth>1{
            let item=commentparts.find(x=>el.body==x.first())
            if item!=none and item.first() not in seen-comment{
              seen-comment.push(item.first())
              if has(s(item.last())){s(item.last());parbreak()}
            }
          }
        }
      }
      if current==1{methodextras()}
      if current==3{commentextras(existing:seen-comment)}
      for i in range(defs.len()){if i not in handled and indices.at(i)==none{emit(i)}}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let supplements()={
    field([Appendix],s("appendix"))
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  let capture(f,mark:false)=context {
    let p=oni-parts(f)
    let a=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:a.body,title:a.title,translated:a.translated,note:a.note,footnotes:a.footnotes))<mfm-art>])
    if mark{block(above:4pt,below:4pt)[#f.supplement #n is supplied separately.]}
  }
  let replay(kind,legend:false)=context {
    let items=query(<mfm-art>).map(x=>x.value).filter(x=>x.kind==kind)
    for (i,a) in items.enumerate(){
      if not legend and i>0{pagebreak(weak:true)}
      let cap=if a.n!=none{block(width:100%,sticky:kind==table,below:5pt)[#strong[#a.supplement #a.n.] #if a.title!=none{a.title}]}else{a.title}
      if legend or kind==table{cap}
      if not legend{if kind==table{a.body}else{align(center,a.body);cap}}
      if a.translated!=none{block(a.translated)}
      if a.note!=none{block(a.note)}
      if not legend{a.footnotes}
    }
  }
  let independent(kind)={
    {
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<mfm-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):f=>capture(f)
      show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<mfm-art>])
      front();body();s("tables");s("figures")
    }
    replay(kind)
    if kind==image{field([Figure legends],s("figure-legends"))}
  }
  show footnote.entry:e=>context {
    if mode not in ("tables-file","figures-file") or not query(<mfm-note>).any(x=>x.value==e.note.location()){e}
  }
  if mode=="title-page"{named-page()}
  else if mode=="figures-file"{set footnote.entry(separator:none);independent(image)}
  else if mode=="tables-file"{set footnote.entry(separator:none);independent(table)}
  else if mode=="highlights"{title();field([Highlights],s("highlights"))}
  else if mode=="cover-letter"{title();if named{field([Cover letter],s("cover-letter"))}}
  else if mode=="graphical-abstract"{field([Graphical abstract],s("graphical-abstract"))}
  else if mode=="supplement"{title();supplements();refs()}
  else{
    if named{named-page();pagebreak(weak:true)}
    title()
    {
      show figure.where(kind:image):f=>if complete{f}else{capture(f,mark:true)}
      front()
      body()
      field([Glossary],s("glossary"))
      field([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],safe("ai-declaration","ai-declaration-blind"))
      refs()
      if has(s("tables")){s("tables");parbreak()}
      if has(s("figures")){if complete{s("figures")}else{show figure.where(kind:image):f=>capture(f);s("figures")}}
    }
    if not complete{context if query(<mfm-art>).len()>0 or has(s("figure-legends")){heading[Figure legends];replay(image,legend:true);s("figure-legends")}}
    else{field([Figure legends],s("figure-legends"))}
    if complete{supplements();field([Highlights],s("highlights"));field([Graphical abstract],s("graphical-abstract"));if named{field([Cover letter],s("cover-letter"))}}
    else{
      if ("appendix","supplementary","supplementary-references").any(k=>has(s(k))){[Supplementary material is supplied separately.];parbreak()}
      if has(s("highlights")){[Highlights are supplied separately.];parbreak()}
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
    }
  }
}
