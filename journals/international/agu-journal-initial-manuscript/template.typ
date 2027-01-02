#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let ess=get("journal_profile")=="ess"
  let mode=meta.at("document_part",default:"main")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ],"")
  let contribution-key=if meta.is_blind{"author-contributions-blind"}else{"author-contributions"}
  let authors=if meta.is_blind{()}else{meta.authors}
  let au-units(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(x=>x!="").dedup()
  let units=authors.map(au-units).flatten().dedup()
  let primary=authors.find(a=>a.name==get("corresponding_author"))
  if primary==none{primary=authors.find(a=>a.at("email",default:"")!="")}
  let names=authors.map(a=>{
    let marks=au-units(a).map(u=>str(units.position(x=>x==u)+1))
    [#a.name#if marks.len()>0{super(marks.join(","))}#if ess and a.at("present_address",default:"") not in (none,""){footnote([Present address: #a.present_address])}]
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  let journal=if ess{"Earth and Space Science"}else{get("journal_name")}
  let source-font=latin-serif
  set page(paper:"a4",margin:(left:97.2pt,right:102pt,top:69pt,bottom:104pt),
     header-ascent:33pt,footer-descent:24pt,numbering:none,
     header:if journal!=""{align(center,text(font:source-font,size:9pt,[manuscript submitted to #journal]))}else{none},
     footer:context{
       let p=counter(page).get().first()
       align(center,text(font:source-font,size:9pt,"–"+str(p)+"–"))
     })
  set text(font:source-font,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:23.9pt,leading:2pt,spacing:2pt,justify:true)
  set par.line(numbering:if meta.at("line_numbers",default:true){n=>text(font:latin-sans,size:5pt,str(n))}else{none},number-margin:left,
    number-clearance:21.9pt,number-align:right,numbering-scope:"document")
  let front(b,size,spacing,bold:false,alignment:center)=block(width:100%,above:spacing,below:0pt,{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    align(alignment,text(b,size:size,weight:if bold{"bold"}else{"regular"}))
  })
  let supplement()={
    set par.line(numbering:none)
    set heading(numbering:"S1")
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    front([Supporting Information],14.4pt,0pt,bold:true)
    front(meta.title,12pt,10pt,bold:true)
    if names.len()>0{front(names.join([, ]),10pt,10pt,bold:true)}
    if units.len()>0{front(units.enumerate().map(((i,u))=>[#super(str(i+1))#u]).join(linebreak()),8pt,8pt)}
    if has("supplement-description"){slots.at("supplement-description")}
    slots.at("supplement",default:[])
  }
  if mode=="supplement"{supplement();return}
  front(meta.title,14.4pt,0pt,bold:true)
  if ess and get("ess_article_type")!=""{front(get("ess_article_type"),10pt,4pt)}
  if names.len()>0{
    front(names.join([, ]),10pt,20pt,bold:true)
    if units.len()>0{
      front(units.enumerate().map(((i,u))=>[#super(str(i+1))#u]).join(linebreak()),8pt,15pt)
    }
  }
  let keys=("key_point_1","key_point_2","key_point_3").map(k=>get(k)).filter(t=>t!="")
  if keys.len()>0{
    front([Key Points:],10pt,29pt,bold:true,alignment:left)
    pad(left:18.3pt,list(..keys))
  }
  if primary!=none{
    let id=if ess and get("corresponding_orcid")==""{primary.at("orcid",default:"")}else{get("corresponding_orcid")}
    set par.line(numbering:none)
    place(bottom,scope:"parent",float:true,clearance:8pt,
      block(width:100%,text(size:9pt,[Corresponding author: #primary.name#if primary.at("email",default:"")!=""{[, #link("mailto:"+primary.email,primary.email)]}#if id!=""{[, ORCID: #link("https://orcid.org/"+id,id)]}])))
  }
  pagebreak()
  if "abstract" in slots{
    block(width:100%,sticky:true,[*Abstract*])
    block(width:100%,{set par(first-line-indent:0pt);slots.abstract})
  }
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:3):set text(size:10pt,weight:"bold")
  show heading.where(level:4):it=>block(width:100%,sticky:true,text(it.body,size:10pt,weight:"bold",style:"italic"))
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10pt,weight:"bold",style:"italic")
  let plain=get("plain_language_summary")
  if plain!=""{heading(numbering:none)[Plain Language Summary];plain}
  if meta.keywords_list.len()>0 {front([#strong([Keywords:]) #meta.keywords_list.join(", ")],10pt,6pt,alignment:left)}
  set figure.caption(separator:[: ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set par.line(numbering:none)
  show figure:set block(above:8pt,below:8pt)
  show table:set par.line(numbering:none)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  // Use the engine’s accessible repeated-header table rules, without nesting tables.
  set table(inset:3pt)
  set math.equation(numbering:"(1)",number-align:right)
  slots.body
  {
  if "appendix" in slots{
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    let appendix-number(n) = numbering("A1", calc.max(1, counter(heading).get().first()), n)
    show figure.where(kind:image):set figure(numbering:appendix-number)
    show figure.where(kind:table):set figure(numbering:appendix-number)
    set math.equation(numbering:n=>[(#appendix-number(n))])
    let reset-objects() = {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    let nodes = slots.appendix.fields().at("children", default:(slots.appendix,))
    reset-objects()
    for node in nodes {
      if node.func()==heading and node.depth==1 {reset-objects()}
      node
    }
  }
  }
  if not meta.is_blind and ("acknowledgements" in slots or get("funding")!=""){
    heading(numbering:none)[Acknowledgments]
    if "acknowledgements" in slots{slots.acknowledgements}
    if get("funding")!=""{parbreak();get("funding")}
  }
  if has(contribution-key) or (ess and not meta.is_blind and (has("body") or has("abstract"))){
    heading(numbering:none)[Author Contributions]
    slots.at(contribution-key,default:[])
  }
  let open-data=if meta.is_blind{get("anonymous_data_availability")}else{get("data_availability")}
  let open-code=if meta.is_blind{get("anonymous_software_availability")}else{get("software_availability")}
  if open-data!="" or open-code!=""{heading(numbering:none)[Open Research Section];open-data;if open-data!="" and open-code!=""{parbreak()};open-code}
  let global=if meta.is_blind{get("anonymous_global_research")}else{get("global_research")}
  if global!=""{heading(numbering:none)[Inclusion in Global Research Statement];global}
  let disclosures=if meta.is_blind{get("anonymous_disclosures")}else{get("disclosures")}
  if disclosures!=""{heading(numbering:none)[Conflict of Interest Declaration];disclosures}
  if has("bibliography") or has("bib_manual"){
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(slots.bibliography,size:10pt,leading:2pt,entry-spacing:2pt)}
    else{slots.bib_manual}
  }
  slots.at("tables",default:[])
  slots.at("figures",default:[])
  if has("supplement") or has("supplement-description"){
    if mode=="complete"{pagebreak(weak:true);supplement()}
    else{block([Supporting Information is supplied separately.])}
  }

}
