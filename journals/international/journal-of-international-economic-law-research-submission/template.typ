#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"manuscript")
  let jfr=g("journal_profile",d:"jiel")=="jfr"
  let jel=g("journal_profile",d:"jiel")=="jel"
  let reciel=g("journal_profile",d:"jiel")=="reciel"
  let tail-tables=jfr and mode in ("manuscript","revision")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:if jfr{(..n)=>if n.pos().len()==1{numbering("I.",n.pos().first())}else if n.pos().len()==2{numbering("1.",n.pos().last())}else{numbering("(a)",n.pos().last())}}else{none})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):h=>if jfr and h.numbering!=none{context{block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([#numbering(h.numbering,..counter(heading).at(h.location())) #upper(h.body)]))}}else{h}
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(gap:15.6pt)
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  let meaningful-alt(values,title)=values.filter(a=>a not in (none,"") and a.replace(regex("[[:space:]]+")," ")!=number-text(title).replace(regex("[[:space:]]+")," ")).dedup()
  let graphic-alt(c) = {
    if c==none {return ()}
    if c.func()==image {return if has(c.at("alt",default:none)){(c.alt,)}else{()}}
    let out=()
    for child in c.at("children",default:()){out+=graphic-alt(child)}
    if c.has("body"){out+=graphic-alt(c.body)}
    out
  }
  show: oni-figures.with(layout:p=>{
    if p.above{p.captions;v(4pt);p.body}else{p.body;v(4pt);p.captions}
    let alt=meaningful-alt(graphic-alt(p.body),p.title)
    if p.kind==image {block(above:4pt,[#strong[Alt text:] #if alt.len()>0{alt.join("; ")}else{[A description of this figure for readers who cannot see it is needed.]}])}
    if p.note!=none{block(above:4pt,p.note)}
    p.footnotes
  })
  let field(label,k)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let flow(x)=if has(x){x;parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let identity(compact:false)=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(x=>x.name).filter(has).dedup()
      if compact{block(width:100%,[#strong(a.name)#if units.len()>0{[: #units.join("; ")]}])}
      else{block(width:100%,sticky:true,[#strong(a.name)#if reciel and has(a.at("present_address",default:"")){footnote(numbering:"a")[Present address: #a.present_address]}]);if units.len()>0{block(width:100%,units.join("; "))}}
      if not reciel and has(a.at("present_address",default:"")){block(width:100%,[Present address: #a.present_address])}
      if a.at("corresponding",default:false){block(width:100%,[Corresponding author])}
      for k in ("address","email","phone","fax","orcid"){if has(a.at(k,default:"")){block(width:100%,a.at(k))}}
    }
    field([Author positions and roles],"author-details")
    field([Contact details],"contact-details")
    field([Present address details],"present-address")
  }
  let title-info()=if named{
    if reciel{
      title()
      if has(g("short_title")){block([Running title: #g("short_title")])}
      if has(g("word_count")){block([Word count: #g("word_count")])}
      identity()
      for (k,lab) in (("correspondence_address","Postal address"),("telephone","Telephone"),("fax","Fax"),("joint_authorship","Joint authorship")){if has(g(k)){block([#lab: #g(k)])}}
      if has(s("acknowledgements")) or has(s("funding")){heading(numbering:none)[Acknowledgements];flow(s("acknowledgements"));if has(s("funding")){block([*Funding:* #s("funding")])}}
      for (lab,k) in (("Competing interests","conflict-of-interest"),("Data availability","data-availability"),("Ethical statement","ethics"),("AI use disclosure","ai-declaration"),("Author contributions","author-contributions"),("Correspondence","correspondence")){field(lab,k)}
      counter(footnote).update(0)
      return
    }
    if jel{
      title()
      if people.len()>0 or has(s("author-details")) or has(s("contact-details")) or ("correspondence_address","telephone","fax","joint_authorship").any(k=>has(g(k))){
        block(width:100%,align(center,[#people.map(a=>a.name).join(", ")#footnote(numbering:"*",{set text(size:10pt);set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt);identity(compact:true); for (k,label) in (("correspondence_address","Postal address"),("telephone","Telephone"),("fax","Fax"),("joint_authorship","Joint authorship")){if has(g(k)){block([#label: #g(k)])}}})]))
        counter(footnote).update(0)
      }
      field([Competing interests],"conflict-of-interest")
      return
    }
    title()
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if has(g("jel_codes")){block([JEL classifications: #g("jel_codes")])}
    if has(g("correspondence_address")){block([Postal address: #g("correspondence_address")])}
    if has(g("telephone")){block([Telephone: #g("telephone")])}
    if has(g("fax")){block([Fax: #g("fax")])}
    identity(compact:jfr)
    if has(g("joint_authorship")){block([Joint authorship#footnote(g("joint_authorship"))])}
  }
  let cover()=if named{
    if reciel{title-info();field([Cover letter],"cover-letter");return}
    if jel{title-info();field([Cover letter],"cover-letter");field([AI use disclosure],"ai-declaration");return}
    if jfr{
      title-info()
      field([Acknowledgements],"acknowledgements")
      field([Funding],"funding")
      if has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],"cover-letter")}
      field([AI use disclosure],"ai-declaration")
      return
    }
    title()
    if has(g("word_count")){block([Word count: #g("word_count")])}
    identity()
    field([Cover letter],"cover-letter")
    field([AI use disclosure],"ai-declaration")
    if has(g("jel_codes")){block([JEL classifications: #g("jel_codes")])}
    if has(g("joint_authorship")){block([Joint authorship#footnote(g("joint_authorship"))])}
    if has(g("telephone")){block([Telephone: #g("telephone")])}
    if has(g("fax")){block([Fax: #g("fax")])}
    if has(g("correspondence_address")){block([Postal address: #g("correspondence_address")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()={
    let ap=s("appendix")
    if not has(ap){return}
    let pieces=if ap.has("children"){ap.children}else{(ap,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,stop).join()
      }
    }
  }
  let material(include-appendix:true)={
    let body=s("body")
    let pieces=if not has(body){()}else if body.has("children"){body.children}else{(body,)}
    if has(s("introduction")){
      let first=pieces.position(x=>x.func()==heading)
      if first!=none and number-text(pieces.at(first).body).match(regex("(?i)^introduction$"))!=none{
        pieces.insert(first+1,parbreak()+s("introduction")+parbreak())
      }else{heading[Introduction];flow(s("introduction"))}
    }
    flow(pieces.join())
    if has(s("conclusion")) or has(s("conclusions")){
      heading[Conclusion]
      flow((s("conclusion"),s("conclusions")).filter(has).join(parbreak()))
    }
    flow(s("tables"));flow(s("figures"));if include-appendix{appendix()}
  }
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let alt=meaningful-alt(graphic-alt(p.body),p.title)
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if tail-tables{block(width:100%,[Table #n about here; printed at the end of the manuscript.])}
    else if mode=="revision"{
      block(width:100%,[#if f.kind==table{[Table #n is supplied separately.]}else{[Figure #n is supplied separately.]}])
      if f.kind==image{
        block(width:100%,[#strong[Figure #n.] #p.title])
        block(width:100%,[#strong[Alt text:] #if alt.len()>0{alt.join("; ")}else{[A description of this figure for readers who cannot see it is needed.]}])
        if p.note!=none{block(width:100%,p.note)}
      }
    }
  }
  let bare(t)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<submission-art> #if tail-tables{[Table about here; printed at the end of the manuscript.]}else if mode=="revision"{[An unnumbered table is supplied separately.]}])
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):record
    show table:bare
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-note>])}
      pdf.artifact(content.fields().at("children",default:(content,)).filter(n=>n.func()!=footnote).join())
    }else{content}
  }
  let capture-tables(content)={
    show figure.where(kind:table):record
    show table:bare
    content
  }
  let deferred(kind)=context{
    let items=query(<submission-art>).map(x=>x.value).filter(p=>p.kind==kind)
    for (i,p) in items.enumerate(){
      if i>0{pagebreak(weak:true)}
      if p.n!=none{block(width:100%,sticky:true,strong([#p.supplement #p.n]))}
      if p.title!=none{block(width:100%,sticky:true,p.title)}
      if tail-tables and kind==table{p.body}else{align(center,p.body)}
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      if p.footnotes!=none{p.footnotes}
    }
  }
  if mode=="title"{if named{title-info()}else{title(t:[Title page])};return}
  if mode=="cover"{if named{cover()}else{title(t:[Title page])};return}
  if mode=="references"{title(t:[Reference checking copy]);refs();return}
  if mode=="supplement"{title(t:[Supplementary material]);if jfr{appendix()};flow(s("supplement"));field([Supplementary captions],"supplementary-caption");refs();return}
  if mode in ("tables","figures"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<hidden-note>).any(m=>m.value==e.note.location()){e}}
    capture(material(include-appendix:not jfr),source-only:true)
    deferred(if mode=="tables"{table}else{image})
    return
  }
  if (jel or reciel) and named{title-info();if has(s("body")) or has(s("abstract")) or meta.keywords_list.len()>0{pagebreak(weak:true)};title()}else{title();identity()}
  field([Abstract],"abstract")
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  if has(g("word_count")) and not jfr{block(width:100%,[Word count: #g("word_count")])}
  if has(g("jel_codes")){block(width:100%,[JEL classifications: #g("jel_codes")])}
  if named and jfr{field([Acknowledgements],"acknowledgements");field([Funding],"funding")}
  if tail-tables{capture-tables(material(include-appendix:false))}
  else if mode=="revision"{capture(material())}else{material()}
  if mode=="revision" and not jfr{
    context{
      let items=query(<submission-art>).map(x=>x.value)
      if items.any(p=>p.kind==table){flow([Tables are supplied separately.])}
      if items.any(p=>p.kind==image){flow([Artwork is supplied separately.])}
    }
  }
  if named and not jfr and not reciel{
    if jel{
      if has(s("acknowledgements")) or has(s("ai-declaration")){heading(numbering:none)[Acknowledgements];flow(s("acknowledgements"));flow(s("ai-declaration"))}
      field([Funding],"funding")
    }else{field([Acknowledgements],"acknowledgements");field([Funding],"funding")}
  }
  if jel and not named{
    if has(s("ai-declaration-blind")){field([Acknowledgements],"ai-declaration-blind")}
  }
  if named and not reciel{field([Author contributions],"author-contributions");field([Correspondence],"correspondence")}
  if not reciel or not named{field([Ethical statement],if named{"ethics"}else{"ethics-blind"})}
  field([Figure legends],"figure-legends")
  if not (jel or reciel) or not named{field([Competing interests],if named{"conflict-of-interest"}else{"conflict-of-interest-blind"})}
  if not reciel or not named{field([Data availability],if named{"data-availability"}else{"data-availability-blind"})}
  if not jel{if named and not reciel{field([AI use disclosure],"ai-declaration")}else if not named{field([AI use disclosure],"ai-declaration-blind")}}
  field([Data and software references],"data-references")
  if mode=="complete"{refs()}else if has(s("bib_manual")){s("bib_manual");parbreak()}
  if mode=="complete"{
    if has(s("supplement")) or has(s("supplementary-caption")){pagebreak(weak:true);field([Supplementary material],"supplement");field([Supplementary captions],"supplementary-caption")}
    if named and has(s("cover-letter")){pagebreak(weak:true);if reciel{field([Cover letter],"cover-letter")}else{cover()}}
  }else{
    if has(s("supplement")) or has(s("supplementary-caption")) or (jfr and has(s("appendix"))){block(width:100%,[Supplementary material#if jfr and has(s("appendix")){[ (including appendices)]} is supplied as a separate file.])}
    if named and (has(s("cover-letter")) ){block(width:100%,[The cover letter is supplied as a separate file.])}
  }
  if tail-tables{context{if query(<submission-art>).any(m=>m.value.kind==table){pagebreak(weak:true);deferred(table)}}}
}
