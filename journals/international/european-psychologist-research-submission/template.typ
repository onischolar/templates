#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let part=m("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let affiliations(a)=a.at("affiliation_list",default:()).map(x=>x.name).filter(has).dedup()
  let units=people.map(affiliations).flatten().dedup()
  let safe(k)=if named{k}else{k+"-blind"}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>context{
    if it.kind in (table,image){
      block(width:100%,sticky:true,align(left,[#strong[#it.supplement #it.counter.display(it.numbering)]#linebreak()#emph(it.body)]))
    }else{it}
  }
  set figure(gap:6pt)
  set table(stroke:none,inset:4pt,align:left+top)
  show table.cell.where(y:0):set table.cell(stroke:(top:.5pt,bottom:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set math.equation(numbering:"(1)")
  let flow(x)=if has(x){x;parbreak()}
  let field(label,k)=if has(s(k)){heading(numbering:none,label);flow(s(k))}
  let title()=if has(meta.title){block(width:100%,above:15.6pt,below:15.6pt,sticky:true,align(center,strong([#meta.title#if has(m("subtitle")){linebreak();m("subtitle")}])))}
  let authornote(label,k)=if has(s(k)){block(width:100%,[#strong(label): #s(k)])}
  let title-page()={
    set par(first-line-indent:0pt,leading:5.5pt,spacing:11.5pt)
    set text(size:11pt)
    if has(m("article_type")){block(width:100%,below:12pt,text(font:("Calibri",)+latin-sans,size:20pt,m("article_type")))}
    if has(meta.title){block(width:100%,below:12pt,text(font:("Calibri",)+latin-sans,size:28pt,meta.title))}
    if has(m("subtitle")){block(width:100%,below:12pt,text(font:("Calibri",)+latin-sans,size:18pt,m("subtitle")))}
    if not named{return}
    if people.len()>0{
      for a in people{block(width:100%,text(font:("Calibri",)+latin-sans,size:14pt,[#a.name#if units.len()>1{super(affiliations(a).map(u=>str(units.position(v=>v==u)+1)).join(","))}]))}
      for (i,u) in units.enumerate(){block(width:100%,text(font:("Calibri",)+latin-sans,size:12pt,[#if units.len()>1{super(str(i+1))} #u]))}
      for a in people{
        if has(a.at("present_address",default:"")){block(width:100%,[#a.name — Present address: #a.present_address])}
      }
      let correspondents=people.filter(a=>a.at("corresponding",default:false))
      if correspondents.len()>0 or has(m("correspondence_address")){
        block(width:100%,sticky:true,strong([Correspondence]))
        for a in correspondents{
          block(width:100%,a.name)
          for k in ("address","email","phone"){if has(a.at(k,default:"")){block(a.at(k))}}
        }
        if has(m("correspondence_address")){flow(m("correspondence_address"))}
      }
    }
    flow(s("contact-details"))
    field([Present address details],"present-address")
    let title-section(label,items)=if has(items){block(width:100%,above:18pt,sticky:true,text(font:("Arial",)+latin-sans,size:10pt,weight:"bold",label));flow(items)}
    flow(s("author-note"))
    title-section([Acknowledgments],s("acknowledgements"))
    let conflict=if has(s("conflict-of-interest")){s("conflict-of-interest")}else if m("conflict_status")=="none"{[The authors declare that they have no conflict of interest to disclose.]}
    let conflicts=(s("disclosures"),conflict).filter(has).join(parbreak())
    title-section([Conflict of Interest],conflicts)
    let publication=(s("ai-declaration"),s("ethics"),s("consent-publication"),s("editor-authorship")).filter(has).join(parbreak())
    title-section([Publication Ethics],publication)
    title-section([Authorship],s("author-contributions"))
    title-section([Open Science],(s("data-availability"),s("open-science"),s("preregistration")).filter(has).join(parbreak()))
    if has(s("funding")){title-section([Funding],s("funding"))}
    else if m("funding_status")=="none"{title-section([Funding],[The authors did not receive any funding for the research presented in this article.])}
    if has(m("word_count")){block(width:100%,[Word count: #m("word_count")])}
  }
  let abstract()={
    heading[Abstract]
    {set par(first-line-indent:0pt);flow(s("abstract"))}
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let ethics()={
    authornote([Ethics Approval],safe("ethics"))
    authornote([Consent Statement],safe("consent-publication"))
  }
  let body()={
    let material=s("body")
    let chunks=if not has(material){()}else if material.has("children"){material.children}else{(material,)}
    if has(s("introduction")){
      let pos=chunks.position(x=>x.func()==heading and number-text(x.body).match(regex("(?i)^introduction$"))!=none)
      if pos!=none{chunks.insert(pos+1,parbreak()+s("introduction")+parbreak())}
      else{flow(s("introduction"))}
    }
    let meth=chunks.position(x=>x.func()==heading and number-text(x.body).match(regex("(?i)^(method|methods|methodology|materials and methods)$"))!=none)
    let method=ethics()
    if has(method) and meth!=none{chunks.insert(meth+1,parbreak()+method+parbreak())}
    let extra=(s("conclusion"),s("conclusions")).filter(has).join(parbreak())
    let end=chunks.position(x=>x.func()==heading and number-text(x.body).match(regex("(?i)^conclusions?$"))!=none)
    if has(extra) and end!=none{chunks.insert(end+1,parbreak()+extra+parbreak())}
    flow(chunks.join())
    if has(method) and meth==none{heading[Method];flow(method)}
    if has(extra) and end==none{heading[Conclusion];flow(extra)}
    flow(s("tables"));flow(s("figures"))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{flow(s("bib_manual"))}
  }
  let appendix()=if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    flow(s("appendix"))
  }
  let supplement()={
    heading[Electronic Supplementary Material]
    flow(s("supplement"))
    flow(s("supplementary-caption"))
  }
  let coverletter()={heading[Cover Letter];flow(s(safe("cover-letter")))}
  if part=="title"{set page(paper:"a4",margin:(top:70.9pt,bottom:56.7pt,left:70.9pt,right:70.9pt));title-page();return}
  if part=="cover"{coverletter();return}
  if part=="biography"{heading[Author Biographies];if named{flow(s("author-biography"));flow(s("author-photo"))};return}
  if part=="supplement"{supplement();refs();return}
  if named{
    page(paper:"a4",margin:(top:70.9pt,bottom:56.7pt,left:70.9pt,right:70.9pt),numbering:"1",number-align:top+right,title-page())
  }else{title()}
  if has(s("abstract")){abstract();if has(s("body")) or has(s("introduction")){pagebreak(weak:true);title()}}
  body()
  field([Figure Legends],"figure-legends")
  if not named{field([Authorship],"author-contributions-blind")}
  if not named{field([Data Availability],"data-availability-blind");field([Open Science],"open-science-blind");field([Preregistration],"preregistration-blind")}
  field([Electronic Supplementary Material],"esm-list")
  if has(s("supplement")) or has(s("supplementary-caption")){block(width:100%,[Electronic supplementary material is supplied separately.])}
  field([Declaration of Generative AI and AI-assisted technologies in the writing process],safe("ai-declaration"))
  refs()
  appendix()
  if part=="complete"{
    if has(s("supplement")) or has(s("supplementary-caption")){pagebreak(weak:true);supplement()}
    if has(s(safe("cover-letter"))){pagebreak(weak:true);coverletter()}
    if named and (has(s("author-biography")) or has(s("author-photo"))){pagebreak(weak:true);field([Author Biographies],"author-biography");flow(s("author-photo"))}
  }else{
    if has(s(safe("cover-letter"))){block(width:100%,[The cover letter is supplied separately.])}
    if named and (has(s("author-biography")) or has(s("author-photo"))){block(width:100%,[Author biographies and photographs are supplied separately after acceptance.])}
  }
}
