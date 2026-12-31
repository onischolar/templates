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
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let title-page()={
    set par(leading:lead,spacing:lead)
    if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
    pair([Brief title],m("brief_title"))
    pair([Running title],m("running_title"))
    let counts=(([Word count],m("word_count")),([Abstract word count],m("abstract_word_count"))).filter(x=>has(x.last())).map(((l,v))=>[*#l:* #v])
    if counts.len()>0{counts.join([; ]);parbreak()}
    if named{
      let degrees=m("author_degrees").split(";")
      let joint=m("joint_authors").split(regex("\\s*;\\s*")).filter(x=>x!="")
      if authors.len()>0{authors.enumerate().map(((i,a))=>{let degree=degrees.at(i,default:"");[#a.name#if a.name in joint{super("†")}#if has(degree){[, #degree]}#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(","))}]}).join([; ]);parbreak()}
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      if joint.any(n=>authors.any(a=>a.name==n)){[† These authors contributed equally.];parbreak()}
      pair([Funding],if has(s("funding")){s("funding")}else if m("funding_status")=="none"{[No specific funding was received.]})
      pair([Disclosures],if has(s("competing-interests")){s("competing-interests")}else if m("conflict_status")=="none"{[The authors report no relationships with industry.]})
      pair([Conflict of interest],s("conflict-of-interest"))
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{contacts=authors.filter(a=>has(a.at("email",default:"")))}
      if contacts.len()>0 or has(m("correspondence_address")){
        let contact-lines=contacts.map(a=>[#a.name#if has(a.at("email",default:"")){[, #a.email]}])
        let extra=(([Postal address],"correspondence_address"),([Telephone],"correspondence_phone"),([Fax],"correspondence_fax"),([X handle],"social_handle")).filter(x=>has(m(x.last()))).map(((l,k))=>[*#l:* #m(k)])
        pair([Address for correspondence],(contact-lines+extra).join([; ]))
      }
      pair([Tweet],m("social_summary"))
      pair([Acknowledgements],s("acknowledgements"))
    }
  }
  let abs-parts=((("abstract-background",),[Background]),(("abstract-objective","abstract-objectives"),[Objectives]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusions]))
  let abs-ready=has(s("abstract")) or abs-parts.any(p=>p.first().any(k=>has(s(k))))
  let abstract-page()={
    if abs-ready{
      heading[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (keys,l) in abs-parts{
        let v=keys.map(s).filter(has)
        if v.len()>0{pair(l,v.join([#parbreak()]))}
      }
    }
    if meta.keywords_list.len()>0{pair([Key Words],meta.keywords_list.join("; "))}
    pair([Trial registration],m("trial_registration"))
    if has(s("abbreviations")){pagebreak(weak:true);field([Abbreviations],s("abbreviations"))}
  }
  let priv(k)=s(if named{k}else{"anonymous-"+k})
  let body-content()={
    let ordered=((("introduction"),[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let keys=ordered.map(x=>x.first())
    let match-head(h)={
      if h==none{return ()}
      let label=lower(h.body.at("text",default:""))
      if label in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
      let aliases=(background:"introduction","materials and methods":"methods","patients and methods":"methods","subjects, materials and methods":"methods",conclusion:"conclusions")
      let k=aliases.at(label,default:label)
      if k in keys{(k,)}else{()}
    }
    let ppi()={
      field([Ethical approval],priv("ethics"),level:2)
      field([Informed consent],priv("consent"),level:2)
    }
    let filled(k)=has(s(k)) or (k=="methods" and (has(priv("ethics")) or has(priv("consent")))) or (k=="discussion" and has(s("limitations")))
    let print-slot(k,l)={heading(l);if has(s(k)){s(k);parbreak()};if k=="methods"{ppi()};if k=="discussion"{field([Study Limitations],s("limitations"),level:2)}}
    let doc=s("body")
    let groups=()
    let g=(head:none,items:())
    for n in if has(doc){doc.at("children",default:(doc,))}else{()}{
      if n.func()==heading and n.depth==1{
        if g.head!=none or g.items.len()>0{groups.push(g)}
        g=(head:n,items:())
      }else{g.items.push(n)}
    }
    if g.head!=none or g.items.len()>0{groups.push(g)}
    let represented=groups.map(g=>match-head(g.head)).flatten()
    let emitted=()
    for g in groups{
      let matched=match-head(g.head)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>keys.position(x=>x==k)))
        for (k,l) in ordered.slice(0,at){
          if k not in represented and k not in emitted and filled(k){print-slot(k,l);emitted.push(k)}
        }
      }
      if g.head!=none{g.head}
      for k in matched{if k not in emitted and has(s(k)){s(k);parbreak()}}
      g.items.join()
      if "methods" in matched and "methods" not in emitted{ppi()}
      if "discussion" in matched and "discussion" not in emitted{field([Study Limitations],s("limitations"),level:2)}
      emitted+=matched
      parbreak()
    }
    for (k,l) in ordered{if k not in emitted and filled(k){print-slot(k,l)}}
    field([AI disclosure],s("ai-disclosure"))
    field([Data availability],priv("data-availability"))
    s("tables");s("figures")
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
  let replay(kind,legends:false,art-only:false)=context{
    for (i,item) in query(<jacc-item>).map(q=>q.value).filter(v=>v.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if has(item.n) or has(item.title){block(width:100%,above:6pt,below:6pt,sticky:kind==table,if kind==table{align(center,[#if has(item.n){[#item.supplement #item.n. ]}#item.title])}else{[#if has(item.n){[#item.supplement #item.n. ]}#item.title]})}
      if kind==table{cap;table-notes(item.body,i,note:item.note)}
      else{if not legends{align(center,item.body)};if not art-only{cap;if has(item.note){block(item.note)}}else if has(item.n){block([#item.supplement #item.n])}}
      if not art-only{if has(item.translated){block(item.translated)};item.footnotes}
    }
  }
  let refs()=if has(s("bibliography")){heading[References];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
  let central()={
    set figure(numbering:none)
    heading[Central Illustration]
    s("central-illustration")
    s("central-illustration-legend")
  }
  let supplemental-keys=(("supplementary-methods",[Supplemental Methods]),("supplementary-results",[Supplemental Results]),("appendix",[Online Appendix]),("supplementary",[Additional Supplemental Material]),("supplementary-references",[Supplemental References]))
  let supplemental=supplemental-keys.any(p=>has(s(p.first())))
  let supplements()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(heading).update(0)
    show figure.where(kind:image):set figure(supplement:[Supplemental Figure],numbering:"1")
    show figure.where(kind:table):set figure(supplement:[Supplemental Table],numbering:"1")
    set heading(numbering:"A.1",supplement:[Appendix])
    heading(numbering:none,outlined:false)[Online Appendix]
    outline(title:[Contents],depth:1,target:heading.where(supplement:[Appendix]))
    pagebreak(weak:true)
    for (k,l) in supplemental-keys{field(l,s(k))}
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover"{
    if named{field([Cover Letter],s("cover-letter"));field([Ethical approval],s("ethics"))}
    else{heading[Cover Letter]}
  }
  else if mode=="central"{central()}
  else if mode=="supplement"{supplements();refs()}
  else if mode=="figures"{capture(body-content(),source-only:true);replay(image);s("figure-legends")}
  else{
    title-page()
    if abs-ready{pagebreak(weak:true)}
    abstract-page()
    if abs-ready{pagebreak(weak:true)}
    capture(body-content())
    if ("clinical-perspectives","what-is-known","what-is-new","what-is-next").any(k=>has(s(k))){
      pagebreak(weak:true)
      heading[Clinical Perspectives]
      s("clinical-perspectives")
      pair([What Is Known?],s("what-is-known"))
      pair([What Is New?],s("what-is-new"))
      pair([What Is Next?],s("what-is-next"))
    }
    if named{field([Author contributions],s("author-contributions"));field([CRediT],s("credit"))}
    if has(s("bibliography")){pagebreak(weak:true);refs()}
    context if query(<jacc-item>).any(q=>q.value.kind==image) or has(s("figure-legends")) or has(s("central-illustration-legend")){
      pagebreak(weak:true)
      heading[Figure Legends]
      replay(image,legends:true)
      s("figure-legends")
      field([Central Illustration],s("central-illustration-legend"))
    }
    if has(s("video-legends")){pagebreak(weak:true);field([Video Legends],s("video-legends"))}
    context if query(<jacc-item>).any(q=>q.value.kind==table){pagebreak(weak:true);replay(table)}
    if complete{
      context if query(<jacc-item>).any(q=>q.value.kind==image){pagebreak(weak:true);replay(image,art-only:true)}
      if has(s("central-illustration")){pagebreak(weak:true);central()}
      if supplemental{pagebreak(weak:true);supplements()}
      if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover Letter],s("cover-letter"))}
    }else{
      if has(s("central-illustration")){[Central Illustration is supplied separately.];parbreak()}
      if supplemental{[Online Appendix is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[Cover letter is supplied separately.]}
    }
  }
}
