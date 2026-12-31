#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let kind=m("article_type",default:"original")
  let lead=15.6pt
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show figure.caption:set par(leading:lead)
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let title()=if has(meta.title){block(width:100%,sticky:true,text(weight:"bold",size:16pt,meta.title))}
  let field(label,v)=if has(v){[*#label:* #v];parbreak()}
  let part(label,v,required:false)=if has(v) or required{
    heading(numbering:none,label)
    if has(v){v;parbreak()}
  }
  let front()={
    title()
    field([Article type],(original:[Research],review:[Review],commentary:[Commentary],conflicting:[Conflicting report],meeting:[Meeting report],methodology:[Methodology],short:[Short report],micro:[Micro report]).at(kind))
    if named{
      let affiliations(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let orgs=authors.map(affiliations).flatten().dedup()
      if authors.len()>0{
        authors.map(a=>[
          #a.name
          #if affiliations(a).len()>0{super(affiliations(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
          #if a.at("corresponding",default:false){super("*")}
        ]).join([, ])
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors{
        if ("email","orcid","address","phone").any(k=>has(a.at(k,default:""))){
          [#a.name — #a.at("email",default:"") #a.at("orcid",default:"") #a.at("address",default:"") #a.at("phone",default:"")]
          parbreak()
        }
      }
      if has(s("author-contacts")){s("author-contacts");parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      if c.len()>0 or has(m("correspondence_address")){
        heading(numbering:none,[Corresponding author])
        for a in c{field([Name],a.name);field([Email],a.at("email",default:""))}
        field([Mailing address],m("correspondence_address"))
        field([Telephone],m("correspondence_phone"))
      }
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let supp()={
    title()
    part([Supplementary material],s("supplementary"))
    refs()
  }
  let declaration(label,k)={
    heading(level:2,numbering:none,label)
    if has(safe(k)){safe(k)}else{[Not applicable]}
    parbreak()
  }
  if mode=="summary"{title();part([Plain language title],s("plain-language-title"));part([Plain language summary],s("plain-language-summary"));return}
  if mode=="supplement"{supp();return}
  if mode=="cover"{front();if named{part([Cover letter],s("cover-letter"))};return}
  front()
  let writing=has(s("body")) or has(s("abstract"))
  if has(s("abstract")) or has(safe("trial-registration")){
    heading(numbering:none,[Abstract])
    if has(s("abstract")){s("abstract");parbreak()}
    field([Clinical trial registration],safe("trial-registration"))
  }
  if meta.keywords_list.len()>0{field([Keywords],meta.keywords_list.join("; "))}
  if mode!="complete" and (has(s("plain-language-title")) or has(s("plain-language-summary"))){[The plain language summary is entered separately in the submission system.];parbreak()}
  let body=s("body")
  if has(body){body}
  if named{
    part([Acknowledgment],s("acknowledgements"))
    part([Author Contributions],s("author-contributions"),required:writing)
  }
  if writing or ("ethics","consent","consent-publication","competing-interests","funding","data-availability").any(k=>has(safe(k))){
    heading(numbering:none,[Statements and Declarations])
    declaration([Ethical considerations],"ethics")
    declaration([Consent to participate],"consent")
    declaration([Consent for publication],"consent-publication")
    declaration([Declaration of conflicting interest],"competing-interests")
    declaration([Funding statement],"funding")
    declaration([Data availability],"data-availability")
  }
  part([Generative AI declaration],safe("ai-declaration"))
  refs()
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  part([Tables],s("tables"))
  part([Figures],s("figures"))
  part([Figure legends],s("figure-legends"))
  if mode=="complete"{
    if has(s("plain-language-title")) or has(s("plain-language-summary")){pagebreak(weak:true);part([Plain language title],s("plain-language-title"));part([Plain language summary],s("plain-language-summary"))}
    if has(s("supplementary")){pagebreak(weak:true);part([Supplementary material],s("supplementary"))}
    if named and has(s("cover-letter")){pagebreak(weak:true);part([Cover letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
  }
}
