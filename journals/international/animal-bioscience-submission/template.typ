#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affiliations=authors.map(units).flatten().dedup()
  let correspondents=authors.filter(a=>a.at("corresponding",default:false))
  if correspondents.len()==0{let first=authors.find(a=>has(a.at("email",default:"")));if first!=none{correspondents=(first,)}}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right)
  set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:true) and mode in ("main","preview","title-page")
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:1):upper
  show heading.where(level:2):set text(weight:"bold",style:"normal")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:5):set text(weight:"bold")
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[Figure])
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let section(k,title)=if has(s(k)){
    let c=s(k)
    let nd=c.at("children",default:(c,))
    if not nd.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(numbering:none,title)}
    c
  }
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(weight:"bold",meta.title))}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let title-details()={
    if authors.len()>0{
      block(width:100%,below:8pt,align(center,authors.map(a=>[#a.name#if affiliations.len()>1 and units(a).len()>0{super(units(a).map(u=>str(affiliations.position(x=>x==u)+1)).join(","))}#if a.at("equal_contribution",default:false){super("a")}#if correspondents.any(x=>x.name==a.name){super("*")}]).join(", ")))
      for (i,u) in affiliations.enumerate(){block(width:100%,below:4pt,[#if affiliations.len()>1{super(str(i+1));h(.3em)}#u])}
      if authors.any(a=>a.at("equal_contribution",default:false)){block([#super("a") These authors contributed equally to this work.])}
      for a in authors{
        if (("email","orcid","address","phone","present_address").any(k=>has(a.at(k,default:"")))){
          block(width:100%,below:3pt,[#a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("phone",default:"")){[, #a.phone]}#if has(a.at("orcid",default:"")){[, ORCID: #link(if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid},a.orcid)]}#if has(a.at("present_address",default:"")){[, Present address: #a.present_address]}])
        }
      }
      if correspondents.len()>0{[*Corresponding author(s):* #correspondents.map(x=>x.name).join(", ")];parbreak()}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}
    else{s("bib_manual")}
  }
  let capture-art(content,source-only:false,inline:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:body,title:title,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<ab-art>])
      if inline{f}else if not source-only{notice(if f.kind==image{if g("separate_figures",d:false) and mode!="preview"{[#f.supplement #n is supplied separately.]}else{[#f.supplement #n appears at the manuscript end.]}}else{[#f.supplement #n appears at the manuscript end.]})}
    }
    show table:t=>if inline{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none,alt:none))<ab-art>#if not source-only{notice([An unnumbered table appears at the manuscript end.])}])}
    show image:i=>if inline{i}else{pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:none,alt:i.at("alt",default:none)))<ab-art>]);if not source-only{notice(if g("separate_figures",d:false) and mode!="preview"{[An unnumbered figure is supplied separately.]}else{[An unnumbered figure appears at the manuscript end.]})}}
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ab-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-body(body,note:none)=context{
    let start=here()
    counter("ab-table-note").update(0)
    {
      show footnote:f=>{
        counter("ab-table-note").step()
        context{
          let mark=numbering("1)",counter("ab-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<ab-table-note>]
        }
      }
      body
    }
    if note!=none{block(width:100%,above:4pt,[#emph[Note.] #note])}
    context{
      for m in query(selector(<ab-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let deferred(k,legends:false)=context{
    show table:set par.line(numbering:none)
    show figure:set par.line(numbering:none)
    let items=query(<ab-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends{
      if items.any(x=>x.title!=none){heading(numbering:none)[Figure legends]}
      for x in items{if x.title!=none{block(width:100%,below:8pt,[*#x.supplement #x.n.* #x.title]);if x.note!=none{x.note};if x.translated!=none{x.translated}}}
    }else{
      for (i,x) in items.enumerate(){
        if i>0 or mode in ("main","preview"){pagebreak(weak:true)}
        let cap=if x.title!=none{[*#x.supplement #x.n.* #x.title]}
        if k==table{
          if cap!=none{block(width:100%,sticky:true,below:5pt,cap)}
          table-body(x.body,note:x.note)
        }else{
          if cap!=none{block(width:100%,if mode in ("main","preview"){[#x.supplement #x.n.]}else{cap})};align(center,x.body)
        }
        if x.note!=none and k!=table{x.note}
        if x.translated!=none{x.translated}
        if x.footnotes!=none{x.footnotes}
      }
    }
  }
  set footnote.entry(separator:none)
  show footnote.entry:f=>context{
    if not query(<ab-hidden-note>).any(m=>m.value==f.note.location()) and not query(<ab-table-note>).any(m=>m.value.loc==f.note.location()){f}
  }
  let statement(k,lab,mandatory:false,empty:none)={
    if has(safe(k)) or mandatory{
      heading(numbering:none,lab)
      if has(safe(k)){safe(k);parbreak()}
      else if empty!=none{empty;parbreak()}
    }
  }
  let front()={
    align(center,title())
    title-details()
    if named{
      section("contact-details",[Correspondence])
      section("funding",[Funding])
      section("prior-presentation",[Prior presentation])
      section("preprint",[Preprint])
      if has(g("title_note")){block([#g("title_note")])}
    }
  }
  let abstract()={
    let aps=(("abstract-objective",[Objective]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
    if has(s("abstract")) or aps.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract]
      if g("article_type",d:"Original article")=="Original article"{
        s("abstract")
        for (k,label) in aps{if has(s(k)){block(width:100%,[#strong(label): #s(k)])}}
      }else{
        (s("abstract"),..aps.map(x=>s(x.first()))).filter(has).join([ ])
      }
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.sorted(key:x=>lower(x)).map(x=>if x.len()>0{upper(x.first())+x.slice(1)}else{x}).join("; ")])}
  }
  let has-si=has(s("appendix")) or has(s("supporting-information")) or has(s("supplementary"))
  let support(hidden:false)={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"1",supplement:[Supplement])
    show figure.where(kind:image):set figure(supplement:[Supplement])
    show figure.where(kind:table):set figure(supplement:[Supplement])
    show figure.where(kind:image):f=>{counter(figure.where(kind:table)).step();if hidden{pdf.artifact([])}else{f}}
    show figure.where(kind:table):f=>{counter(figure.where(kind:image)).step();if hidden{pdf.artifact([])}else{f}}
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    if hidden{
      set heading(outlined:false)
      show heading:set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect,table,image):none
      show footnote:none
      pdf.artifact({s("appendix");s("supporting-information");s("supplementary")})
    }else{
      section("appendix",[Appendix])
      section("supporting-information",[Supporting material]);section("supplementary",[Supplementary material])
    }
  }
  let content()={oni-run-in-headings(s("body"),levels:(3,));section("implications",[Implications]);s("tables");s("figures")}
  let statements()={
    statement("competing-interests",[Conflict of interest],mandatory:true,empty:if g("no_conflict",d:false){[No potential conflict of interest relevant to this article was reported.]}else{none})
    if named{section("author-contributions",[Authors’ contribution])}
    statement("funding",[Funding],mandatory:true,empty:if g("no_funding",d:false){[Not applicable.]}else{none})
    if named{heading(numbering:none)[Acknowledgments];if has(s("acknowledgements")){s("acknowledgements")}else if g("no_acknowledgments",d:false){[Not applicable.]}}
    heading(numbering:none)[Supplementary material]
    s("supporting-description")
    if has-si{notice([Supplementary material is supplied separately.])}else if g("no_supplement",d:false) and not has(s("supporting-description")){[Not applicable.]}
    statement("data-availability",[Data availability],mandatory:true)
    statement("ethics",[Ethics approval],mandatory:true,empty:if g("no_ethics",d:false){[Not applicable.]}else{none})
    if has(safe("consent")){safe("consent");parbreak()}
    statement("ai-declaration",[Declaration of generative AI],mandatory:true,empty:if g("no_ai",d:false){[No AI tools were used in this article.]}else{none})
  }
  if mode=="cover-letter"{if named{title();title-details();s("cover-letter")};return}
  if mode=="title-page"{front();return}
  if mode=="supplement"{title();support();return}
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none);show footnote.entry:none
    capture-art(content(),source-only:true)
    deferred(if mode=="tables"{table}else{image},legends:mode=="captions")
    if mode=="captions"{section("figure-legends",[Additional figure legends])}
    return
  }
  front()
  if not (("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions","body","bibliography","bib_manual","appendix","tables","figures","figure-legends","supporting-information","supplementary").any(k=>has(s(k)))){return}
  pagebreak(weak:true)
  abstract()
  pagebreak(weak:true)
  capture-art(content())
  if mode=="main" and has-si{support(hidden:true)}
  statements()
  pagebreak(weak:true)
  refs()
  deferred(table)
  context{if query(<ab-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);deferred(image,legends:true);section("figure-legends",[Additional figure legends])}}
  if mode=="preview" or not g("separate_figures",d:false){deferred(image)}
  if mode=="preview"{
    if has-si{pagebreak(weak:true);support()}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}
  }else if named and has(s("cover-letter")){notice([The cover letter is supplied separately.])}
}
