#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("export_mode",d:"main")
  let l(a,b)=b
  let font=("Bookman Old Style",)+latin-serif
  let aff(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right)
  set text(font:font,size:10pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"GB",hyphenate:false)
  set par(first-line-indent:(amount:10mm,all:false),leading:1.25pt,spacing:1.25pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:11.25pt,below:11.25pt)
  show heading.where(level:1):h=>block(width:100%,sticky:true,above:11.25pt,below:11.25pt,strong(upper(h.body)))
  show heading.where(level:3).or(heading.where(level:4)):set text(size:9pt,style:"italic")
  let title()=if has(meta.title){block(width:100%,sticky:true,below:11.25pt,text(size:12pt,weight:"bold",meta.title))}
  let identities(details:false)=if named and authors.len()>0{
    block(width:100%,below:11.25pt,strong(authors.map(a=>{
      let tags=aff(a).map(u=>str(units.position(v=>v==u)+1)).join(",")
      [#a.name#if has(tags){super(tags)}#if a.at("corresponding",default:false){super([\*])}]
    }).join([, ])))
    if units.len()>0{block(width:100%,below:11.25pt,emph(units.enumerate().map(((i,u))=>[#super(str(i+1))#u]).join("; ")))}
    if details{
      set par(first-line-indent:0pt,justify:false,leading:1.25pt,spacing:1.25pt)
      for (k,t) in (("running_authors",[Running header for authors]),("running_title",[Running header for title])){
        if has(m(k)){block(width:100%,above:7pt,text(size:9pt,style:"italic",[#t: #m(k)]))}
      }
      {
        set text(size:8pt,top-edge:8pt)
        for a in authors.filter(a=>a.at("corresponding",default:false)){
          block(above:9pt,[Corresponding author:]);a.name;parbreak()
          if aff(a).len()>0{aff(a).join("; ");parbreak()}
          if has(a.at("email",default:"")){[E-mail: #a.email];parbreak()}
        }
        if has(m("contact_details")){m("contact_details");parbreak()}
        if has(s("author-contributions")){block(above:8pt,[*Authors’ contributions:*]);s("author-contributions");parbreak()}
        if has(m("citation_names")){block(above:8pt,[*Names for Citation:* #m("citation_names")])}
      }
    }
  }
  let smallsection(t,c)=if has(c){block(width:100%,above:8pt,below:3pt,sticky:true,text(size:8pt,weight:"bold",t));{set text(size:8pt,top-edge:8pt);set par(leading:2.25pt,spacing:2.25pt,first-line-indent:0pt);c};parbreak()}
  if mode=="title-page"{set page(numbering:none);title();identities(details:true);return}
  if mode=="cover-letter"{
    title()
    if named{smallsection([Cover letter],s("cover-letter"));smallsection([Suggested reviewers],s("suggested-reviewers"))}
    return
  }
  if mode=="complete" and named{
    {set page(numbering:none);title();identities(details:true)}
    if not ("abstract","abstract-introduction","abstract-methods","abstract-results","abstract-conclusions","body","bibliography","appendix","figures","tables","methods").any(k=>has(s(k))){return}
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set par.line(numbering:n=>text(size:7pt,str(n)),numbering-scope:"document") if m("line_numbers",d:true)
  title()
  if mode=="main"{identities()}
  let pairs=(("abstract-introduction",[Introduction]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
  let a-parts=pairs.filter(((k,t))=>has(s(k))).map(((k,t))=>[#strong(t): #s(k)])
  if has(s("abstract")) or a-parts.len()>0{
    block(width:100%,sticky:true,above:11.25pt,below:11.25pt,align(center,strong[ABSTRACT]))
    {
      set text(size:9pt,top-edge:9pt)
      set par(first-line-indent:0pt,leading:1.25pt,spacing:1.25pt)
      if has(s("abstract")){s("abstract");parbreak()}
      if a-parts.len()>0{a-parts.join([ ])}
      parbreak()
    }
  }
  if meta.keywords_list.len()>0{block(width:100%,above:11.25pt,below:11.25pt,text(size:9pt,[*Keywords:* #meta.keywords_list.sorted().join(", ")]))}
  if (has(s("abstract")) or a-parts.len()>0) and (has(s("body")) or has(s("methods"))){pagebreak(weak:true)}
  set figure(numbering:"1",gap:6pt)
  set table(align:left+top,inset:3pt)
  show table.cell:set text(size:9pt,top-edge:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.25pt,spacing:1.25pt,justify:false)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt,top-edge:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.25pt,spacing:2.25pt)
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let dest(k,n)=label("mjn-art-"+(if k==table{"table"}else{"figure"})+"-"+str(n))
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=fnum(f)
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<mjn-art>])
  }
  let collect(c)={
    show figure:f=>if f.kind in (image,table){record(f)}else{f}
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t))<mjn-art>])
    c
  }
  show ref:r=>context{
    let f=r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and query(<mjn-art>).any(m=>m.value.at("origin",default:none)==f.location()){
      let sup=if r.supplement==auto{f.supplement}else{r.supplement}
      link(dest(f.kind,fnum(f)),[#if sup!=none{[#sup ]}#numbering(f.numbering,fnum(f))])
    }else{r}
  }
  let method-notes()={
    for (t,k) in (([Ethical approval],if named{"ethics"}else{"ethics-blind"}),([Informed consent],if named{"consent"}else{"consent-blind"})){
      if has(s(k)){block(width:100%,above:4pt,[#strong(t): #s(k)])}
    }
    if has(m("trial_registration")){block(width:100%,above:4pt,[*Trial registration:* #m("trial_registration")])}
  }
  let body()={
    let content=s("body")
    let parts=if has(content){content.at("children",default:(content,))}else{()}
    let is-method(it)=it.func()==heading and it.body in ([Methods],[METHODS],[Methodology],[METHODOLOGY],[Materials and methods],[MATERIALS AND METHODS])
    let is-results(it)=it.func()==heading and it.body in ([Results],[RESULTS],[Findings],[FINDINGS],[Discussion],[DISCUSSION],[Conclusion],[CONCLUSION])
    let need=has(s("methods")) or has(s(if named{"ethics"}else{"ethics-blind"})) or has(s(if named{"consent"}else{"consent-blind"})) or has(m("trial_registration"))
    let in-body=parts.any(is-method)
    let details()={if has(s("methods")){s("methods");parbreak()};method-notes()}
    let appeared=none
    let done=false
    for it in parts{
      if appeared!=none and it.func()==heading and it.depth<=appeared and not done{details();done=true;appeared=none}
      if need and not in-body and not done and is-results(it){heading(numbering:none)[METHODOLOGY];details();done=true}
      it
      if is-method(it) and not done{appeared=it.depth}
    }
    if need and not done{
      if not in-body{heading(numbering:none)[METHODOLOGY]}
      details()
    }
  }
  collect(body())
  for k in ("figures","tables"){if has(s(k)){collect(s(k))}}
  if named{
    let ac=(s("acknowledgements"),s("funding")).filter(has)
    if ac.len()>0{smallsection([Acknowledgement],ac.join(parbreak()))}
  }
  let coi=s(if named{"competing-interests"}else{"competing-interests-blind"})
  if has(coi){smallsection([Conflict of interest],coi)}else if m("conflict_status",d:"statement")=="none"{smallsection([Conflict of interest],[The authors declare no competing interests.])}else if has(s("body")){block(width:100%,sticky:true,above:8pt,below:3pt,text(size:8pt,weight:"bold")[Conflict of interest])}
  if named and mode=="main"{
    if has(s("author-contributions")) or has(m("citation_names")) or has(m("running_authors")) or has(m("running_title")) or has(m("contact_details")){block(above:6pt)[Author contribution and contact information are provided in the separate title page. Select Export file → Title page.]}
    if has(s("cover-letter")) or has(s("suggested-reviewers")){block(above:6pt)[The cover letter and suggested reviewers are prepared separately. Select Export file → Cover letter.]}
  }
  if has(s("bibliography")){
    block(width:100%,sticky:true,above:8pt,below:3pt,text(size:8pt,weight:"bold")[References])
    render-bib(s("bibliography"),size:8pt,leading:2.25pt,entry-spacing:2.25pt,hanging-indent:7.1pt)
  }
  context for x in query(<mjn-art>).map(q=>q.value){
    v(10pt)
    if x.n==none{x.body;continue}
    pdf.artifact([#metadata(none)#dest(x.kind,x.n)])
    let cap=block(width:100%,sticky:x.kind==table,above:5pt,below:5pt,[#strong[#x.supplement #numbering(x.numbering,x.n).] #if x.title!=none{x.title}])
    if x.kind==table{cap;x.body}else{align(center,x.body);align(center,cap)}
    if x.translated!=none{block(text(size:9pt,x.translated))}
    if x.note!=none{block(text(size:8pt,x.note))}
    x.footnotes
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[#l([LAMPIRAN],[APPENDIX]) #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:l([Lampiran],[Appendix]))
    show heading.where(level:1):h=>context{
      pagebreak(weak:true)
      block(width:100%,sticky:true,above:14pt,below:12pt,align(center,strong([#counter(heading).display(h.numbering). #h.body])))
    }
    let part(run)=if run.len()>0{context{
      let a=numbering("A",calc.max(1,counter(heading).get().first()))
      set figure(numbering:n=>a+str(n))
      set math.equation(numbering:n=>[(#a#n)])
      run.join()
    }}
    let parts=s("appendix").at("children",default:(s("appendix"),))
    let run=()
    if not parts.any(x=>x.func()==heading and x.depth==1){heading[ ]}
    for x in parts{
      if x.func()==heading and x.depth==1{part(run);run=();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);x}
      else{run.push(x)}
    }
    part(run)
  }
  if named and mode=="complete" and (has(s("cover-letter")) or has(s("suggested-reviewers"))){
    pagebreak(weak:true)
    set par.line(numbering:none)
    smallsection([Cover letter],s("cover-letter"))
    smallsection([Suggested reviewers],s("suggested-reviewers"))
  }
}
