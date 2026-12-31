#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let mode=m("document_mode",default:"manuscript")
  let complete=mode=="complete"
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead+3pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+12pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular")
  set figure(numbering:"1",gap:6pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set align(center)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let title-page()={
    set par(leading:1.8pt,spacing:3pt)
    show heading:set block(above:8pt,below:4pt)
    if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
    pair([Short title],m("running_title"))
    pair([Word count],m("word_count"))
    pair([Abstract word count],m("abstract_word_count"))
    if named{
      let degrees=m("author_degrees").split(";")
      for (i,a) in authors.enumerate(){
        let degree=degrees.at(i,default:"")
        [#a.name#if has(degree){[, #degree]}#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(","))}]
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      field([Funding],s("funding"))
      field([Disclosures],s("competing-interests"))
      field([Conflict of interest],s("conflict-of-interest"))
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{contacts=authors.filter(a=>has(a.at("email",default:"")))}
      if contacts.len()>0 or has(m("correspondence_address")){
        heading[Address for correspondence]
        for a in contacts{pair([Corresponding author],a.name);pair([Email],a.at("email",default:""))}
        for (l,k) in (([Postal address],"correspondence_address"),([Telephone],"correspondence_phone"),([Fax],"correspondence_fax"),([X handle],"social_handle")){pair(l,m(k))}
      }
      pair([Tweet],m("social_summary"))
      s("equal-contribution")
    }
  }
  let abs-parts=((("abstract-background",),[Background]),(("abstract-objective","abstract-objectives"),[Objectives]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusions]))
  let abs-ready=has(s("abstract")) or abs-parts.any(p=>p.first().any(k=>has(s(k))))
  let abstract-page()={
    set par(leading:1.8pt,spacing:3pt)
    show heading:set block(above:8pt,below:4pt)
    if abs-ready{
      heading[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (keys,l) in abs-parts{
        let v=keys.map(s).filter(has)
        if v.len()>0{pair(l,v.join([#parbreak()]))}
      }
    }
    field([Condensed Abstract],s("condensed-abstract"))
    if meta.keywords_list.len()>0{pair([Key Words],meta.keywords_list.join("; "))}
    pair([Trial registration],m("trial_registration"))
    if has(s("abbreviations")){pagebreak(weak:true);field([Abbreviations],s("abbreviations"))}
  }
  let body-content()={
    field([Introduction],s("introduction"))
    let ethics()={
      if named{field([Ethical approval],s("ethics"));field([Informed consent],s("consent"))}
      else{field([Ethical approval],s("anonymous-ethics"));field([Informed consent],s("anonymous-consent"))}
    }
    if has(s("methods")){heading[Methods];ethics();s("methods");parbreak()}
    let doc=s("body")
    let items=if has(doc){doc.at("children",default:(doc,))}else{()}
    let is-method(el)=el.func()==heading and el.at("body",default:none) in ([Methods],[METHODS],[Materials and Methods],[Materials and methods])
    if not has(s("methods")) and items.any(is-method){
      let i=items.position(is-method)
      items.slice(0,i+1).join()
      ethics()
      items.slice(i+1).join()
    }else{
      if not has(s("methods")){ethics()}
      if has(doc){doc}
    }
    parbreak()
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Study Limitations],s("limitations"),level:2)
    field([Conclusions],s("conclusions"))
    field([AI disclosure],s("ai-disclosure"))
    if named{field([Data availability],s("data-availability"))}
    else{field([Data availability],s("anonymous-data-availability"))}
    s("tables")
    s("figures")
  }
  set footnote.entry(separator:none) if mode=="figures"
  show footnote.entry:e=>context if not query(<table-note>).any(q=>q.value.loc==e.note.location()) and (mode!="figures" or not query(<source-note>).any(q=>q.value==e.note.location())){e}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{f}else{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<jacc-item>])
        if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #if f.kind==table {[is presented after the references.]} else {[is supplied separately.]}])}
      }
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<jacc-item>
      #if not source-only{block(width:100%,above:6pt)[[Unnumbered table] is presented after the references.]}
    ])
    show image:it=>pdf.artifact([
      #metadata((kind:image,n:none,supplement:[Figure],body:it,title:none,translated:none,note:none,footnotes:none))<jacc-item>
      #if not source-only{block(width:100%,above:6pt)[Image is supplied separately.]}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-notes(body,i,note:none)={
    counter("table-note-local").update(0)
    context{
      {show footnote:f=>{
        counter("table-note-local").step()
        context{
          let mark=numbering("a",counter("table-note-local").get().first())
          [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<table-note>]
        }
      };body}
      if has(note){block(note)}
      context for n in query(<table-note>).filter(q=>q.value.table==i){block(width:100%,above:4pt,[#super(n.value.mark) #n.value.body])}
    }
  }
  let replay(kind,legends:false)=context{
    for (i,item) in query(<jacc-item>).map(q=>q.value).filter(v=>v.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if has(item.n) or has(item.title){block(width:100%,above:6pt,below:6pt,sticky:kind==table,if kind==table{align(center,[#if has(item.n){[#item.supplement #item.n. ]}#item.title])}else{[#if has(item.n){[#item.supplement #item.n. ]}#item.title]})}
      if kind==table{cap;table-notes(item.body,i,note:item.note)}
      else{if not legends{align(center,item.body)};cap;if has(item.note){block(item.note)}}
      if has(item.translated){block(item.translated)}
      item.footnotes
    }
  }
  let refs()=if has(s("bibliography")){heading[References];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
  let visual()={
    set figure(numbering:none)
    heading[Visual Abstract]
    s("graphical-abstract")
    s("graphical-abstract-legend")
  }
  let visual-legend()={
    set figure(numbering:none)
    show figure.where(kind:image):it=>context{
      let q=oni-parts(it)
      if q!=none{if has(q.title){q.title;parbreak()};if has(q.translated){q.translated;parbreak()};if has(q.note){q.note;parbreak()};q.footnotes}
    }
    show image:none
    s("graphical-abstract")
    s("graphical-abstract-legend")
  }
  let supplemental-keys=(("supplementary-methods",[Supplemental Methods]),("supplementary-results",[Supplemental Results]),("appendix",[Supplemental Appendix]),("supplementary",[Additional Supplemental Material]),("supplementary-references",[Supplemental References]))
  let supplemental=supplemental-keys.any(p=>has(s(p.first())))
  let supplements()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(heading).update(0)
    show figure.where(kind:image):set figure(supplement:[Supplemental Figure],numbering:"1")
    show figure.where(kind:table):set figure(supplement:[Supplemental Table],numbering:"1")
    set heading(numbering:"A.1",supplement:[Appendix])
    heading(numbering:none,outlined:false)[Supplemental Appendix]
    outline(title:[Contents],depth:1,target:heading.where(supplement:[Appendix]))
    pagebreak(weak:true)
    for (k,l) in supplemental-keys{field(l,s(k))}
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover"{
    if named{field([Cover Letter],s("cover-letter"));field([Ethical approval],s("ethics"))}
    else{heading[Cover Letter]}
  }
  else if mode=="visual"{visual()}
  else if mode=="supplement"{supplements();refs()}
  else if mode=="figures"{capture(body-content(),source-only:true);replay(image);s("figure-legends")}
  else{
    title-page()
    if abs-ready or has(s("abbreviations")) or has(s("condensed-abstract")){pagebreak(weak:true)}
    abstract-page()
    if abs-ready or has(s("abbreviations")) or has(s("condensed-abstract")){pagebreak(weak:true)}
    capture(body-content())
    if ("clinical-perspectives","clinical-competencies","translational-outlook").any(k=>has(s(k))){
      pagebreak(weak:true)
      heading[Clinical Perspectives]
      s("clinical-perspectives")
      field([Clinical Competencies],s("clinical-competencies"),level:2)
      field([Translational Outlook],s("translational-outlook"),level:2)
    }
    field([Highlights],s("highlights"))
    if named{field([Acknowledgments],s("acknowledgements"));field([Author contributions],s("author-contributions"));field([CRediT],s("credit"))}
    if has(s("bibliography")){pagebreak(weak:true);refs()}
    context if query(<jacc-item>).any(q=>q.value.kind==image) or has(s("figure-legends")) or has(s("graphical-abstract-legend")) or (not complete and has(s("graphical-abstract"))){
      pagebreak(weak:true)
      heading[Figure Legends]
      replay(image,legends:true)
      s("figure-legends")
      if not complete and (has(s("graphical-abstract")) or has(s("graphical-abstract-legend"))){heading[Visual Abstract];visual-legend()}
      else if complete and not has(s("graphical-abstract")){field([Visual Abstract],s("graphical-abstract-legend"))}
    }
    if has(s("video-legends")){pagebreak(weak:true);field([Video Legends],s("video-legends"))}
    context if query(<jacc-item>).any(q=>q.value.kind==table){pagebreak(weak:true);replay(table)}
    if complete{
      context if query(<jacc-item>).any(q=>q.value.kind==image){pagebreak(weak:true);replay(image)}
      if has(s("graphical-abstract")){pagebreak(weak:true);visual()}
      if supplemental{pagebreak(weak:true);supplements()}
      if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover Letter],s("cover-letter"))}
    }else{
      if has(s("graphical-abstract")){[Visual Abstract is supplied separately.];parbreak()}
      if supplemental{[Supplemental Appendix is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[Cover letter is supplied separately.]}
    }
  }
}
