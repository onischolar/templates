#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let ap=get("journal_format")=="advanced-photonics"
  let part=meta.at("document_part",default:"manuscript")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if meta.is_blind{()}else{meta.authors}
  let membership(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.at("name",default:"")}}).filter(x=>x!="").dedup()
  let units=authors.map(membership).flatten().dedup()
  let corresponding=authors.find(a=>a.name==get("corresponding_author"))
  if corresponding==none{corresponding=if ap{authors.find(a=>a.at("corresponding",default:false))}else{authors.find(a=>a.at("email",default:"")!="")}}
  let mark(i)=if i==none{""}else{numbering("a",i+1)}
  let names=authors.map(a=>{
    let label=membership(a).map(u=>mark(units.position(x=>x==u))).join(",")
    let star=if corresponding!=none and a.name==corresponding.name{"*"}else{""}
    [#a.name#if label+star!=""{super(label+if label!="" and star!=""{",*"}else{star})}]
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:if get("paper")=="a4"{"a4"}else{"us-letter"},margin:1in,
    header:none,footer-descent:19pt,numbering:none,footer:context align(center,text(font:latin-serif,size:12pt,str(counter(page).get().first()))))
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:17.5pt,justify:true,leading:16.9pt,spacing:16.9pt)
  set par.line(numbering:if part in ("manuscript","complete") and meta.at("line_numbers",default:true){"1"}else{none},number-margin:left,number-clearance:7pt,number-align:right,numbering-scope:"document")
  let front(size,lead,b,weight:"regular",justify:false)=block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:justify)
    text(b,size:size,weight:weight)
  })
  if part=="cover"{
    if named and has(s("cover-letter")){front(16pt,3.12pt,[Cover letter],weight:"bold");front(12pt,3.12pt,meta.title,weight:"bold");s("cover-letter")}
    return
  }
  if part=="response"{if named and has(s("reviewer-response")){front(16pt,3.12pt,[Response to reviewers],weight:"bold");s("reviewer-response")};return}
  if part=="supplement"{if has(s("supplementary")){front(16pt,3.12pt,[Supplementary material],weight:"bold");s("supplementary")};return}
  front(16pt,3.12pt,meta.title,weight:"bold")
  if names.len()>0{
    v(18pt)
    front(12pt,2.4pt,names.join([, ]),weight:"bold")
    if units.len()>0{
      front(10pt,2pt,units.enumerate().map(((i,u))=>[#super(mark(i))#u]).join(linebreak()))
    }
  }
  let jbo=get("journal_format")=="journal-of-biomedical-optics"
  let abstract-parts=if jbo{
    (("abstract-significance",[Significance]),("abstract-aim",[Aim]))
  }else{(("abstract-significance",[Significance]),("abstract-aim",[Aim]),("abstract-purpose",[Purpose]))}
  abstract-parts+=(("abstract-approach",[Approach]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
  let abstract-value(k)=if jbo and k=="abstract-aim"{if has(s(k)){s(k)};if has(s("abstract-purpose")){if has(s(k)){parbreak()};s("abstract-purpose")}}else{s(k)}
  if abstract-parts.any(((k,label))=>has(abstract-value(k))){
    v(24pt)
    front(10pt,2pt,{
      strong[Abstract.]
      if has(s("abstract")){s("abstract")}
      for (k,label) in abstract-parts{if has(abstract-value(k)){parbreak();[#strong[#label:] #abstract-value(k)]}}
    },justify:true)
  }else if "abstract" in slots{v(24pt);front(10pt,2pt,[*Abstract.* #slots.abstract],justify:true)}
  if has(s("plain-language-summary")){v(8pt);front(10pt,2pt,[*Plain-language summary.* #s("plain-language-summary")],justify:true)}
  let keys=meta.at("keywords_list",default:())
  if keys.len()>0{v(8pt);front(10pt,2pt,[*Keywords:* #keys.join(", ").])}
  if corresponding!=none and corresponding.at("email",default:"")!=""{
    v(8pt)
    front(10pt,2pt,[#strong("*")#corresponding.name, #link("mailto:"+corresponding.email,corresponding.email)])
  }
  if ap and named{
    for a in authors{
      if has(a.at("present_address",default:"")){front(10pt,2pt,[Present address (#a.name): #a.present_address])}
      if has(a.at("note",default:"")){front(10pt,2pt,[#a.name: #a.note])}
    }
  }
  v(21pt)
  set heading(numbering:"1.1")
  show heading:set block(above:15pt,below:14pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt,weight:"bold",style:"italic")
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(stroke:.4pt,inset:3pt)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  if (ap or jbo) and has(s("ai-methods")){
    let nodes=s("body").at("children",default:(s("body"),))
    let start=nodes.position(h=>h.func()==heading and h.at("level",default:h.at("depth",default:1))==1 and h.body in ([Methods],[Materials and Methods],[Methodology],[METHODS]))
    let cut=if start==none{nodes.len()}else{range(start+1,nodes.len()).find(i=>nodes.at(i).func()==heading and nodes.at(i).at("level",default:nodes.at(i).at("depth",default:1))==1)}
    let pos=if cut==none{nodes.len()}else{cut}
    nodes.slice(0,pos).join()
    block([*AI use in methods:* #s("ai-methods")])
    nodes.slice(pos).join()
  }else{slots.body;if has(s("ai-methods")){block([*AI use in methods:* #s("ai-methods")])}}
  s("figures")
  s("tables")
  if "appendix" in slots{
    set heading(numbering:(..levels)=>{
      let n=levels.pos()
      if n.len()==1{"Appendix "+numbering("A",n.first())+":"}else{numbering("A.1",..n)}
    })
    counter(heading).update(0)
    slots.appendix
  }
  let note(title,body)={
    heading(level:2,numbering:none,title)
    body
  }
  let disclosures=if meta.is_blind{get("anonymous_disclosures")}else{get("disclosures")}
  let data=if meta.is_blind{get("anonymous_data_availability")}else{get("data_availability")}
  let d-note=s(if named{"disclosures"}else{"anonymous-disclosures"})
  let d-data=s(if named{"data-availability"}else{"anonymous-data-availability"})
  let ai=s(if named{"ai-declaration"}else{"anonymous-ai-declaration"})
  if has(disclosures) or has(d-note){note([Disclosures],{if has(disclosures){disclosures};if has(d-note){if has(disclosures){parbreak()};d-note}})}
  else if named and meta.at("no_competing_interests",default:false){note([Disclosures],[The authors declare no potential conflicts of interest.])}
  if has(data) or has(d-data){note([Code, Data, and Materials Availability],{if has(data){data};if has(d-data){if has(data){parbreak()};d-data}})}
  if (named and ("acknowledgements" in slots or get("funding")!="" or has(s("funding")))) or has(ai){
    note([Acknowledgments],{
      if named and "acknowledgements" in slots{slots.acknowledgements}
      if named and get("funding")!=""{parbreak();get("funding")}
      if named and has(s("funding")){parbreak();s("funding")}
      if has(ai){parbreak();[*AI use disclosure:* #ai]}
    })
  }
  if slots.bibliography!=none and slots.bibliography!=[] or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(slots.bibliography,size:12pt,leading:16.9pt,entry-spacing:16.9pt)}else{s("bib_manual")}
  }
  if not meta.is_blind and "biography" in slots{v(10pt);slots.biography}
  if part=="complete"{
    if named and has(s("cover-letter")){note([Cover letter],s("cover-letter"))}
    if named and has(s("reviewer-response")){note([Response to reviewers],s("reviewer-response"))}
    if has(s("supplementary")){note([Supplementary material],s("supplementary"))}
  }else{
    if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
    if named and has(s("reviewer-response")){block([The response to reviewers is supplied separately.])}
    if has(s("supplementary")){block([Supplementary material is supplied separately.])}
  }
  if meta.at("show_caption_lists",default:true){context{
    for (kind,title) in ((image,[List of Figures]),(table,[List of Tables])){
      let items=query(figure.where(kind:kind)).filter(f=>f.caption!=none)
      if items.len()>0{
        heading(numbering:none,title)
        for f in items{
          let label=counter(figure.where(kind:kind)).at(f.location()).first()
          block(width:100%,inset:(left:17.5pt),grid(columns:(27pt,1fr),link(f.location(),str(label)),f.caption.body))
        }
      }
    }
  }}
}
