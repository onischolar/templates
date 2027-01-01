#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let mode=m("document_mode",default:"main")
  let authors=if named{meta.authors}else{()}
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,lang:"en",region:"GB",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(above:lead+8pt,below:lead,sticky:true)
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let priv(k)=s(if named{k}else{k+"-blind"})
  let title()=if has(meta.title){block(width:100%,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(x=>x.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let identities()=if named{
    for (i,a) in authors.enumerate(){
      [#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))} #if has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}]
      parbreak()
      if has(a.at("email",default:"")){pair([Email],a.email)}
    }
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    let ca=authors.filter(a=>a.at("corresponding",default:false))
    if ca.len()==0{let x=authors.filter(a=>has(a.at("email",default:"")));ca=x.slice(0,calc.min(1,x.len()))}
    for a in ca{pair([Corresponding author],a.name)}
    pair([Postal address],m("correspondence_address"));pair([Telephone],m("correspondence_phone"))
    s("contact-details")
  }
  let declarations(full:false)={
    if named{field([Acknowledgments],s("acknowledgements"));field([Author contributions],s("author-contributions"))}
    if has(priv("funding")){field([Funding],priv("funding"))}else if named and m("funding_status")=="none"{field([Funding],[No funding was received.])}
    if has(priv("conflict-of-interest")){field([Conflict of Interest Statement],priv("conflict-of-interest"))}
    else if named and m("conflict_status")=="none"{field([Conflict of Interest Statement],[The authors declare no conflict of interest.])}
    field([Data Availability Statement],priv("data-availability"))
    if full{field([Ethics approval],priv("ethics"));field([Consent],priv("consent"))}
    field([Permissions],priv("permissions"))
    field([Clinical trial registration],priv("trial-registration"))
    if has(priv("ai-disclosure")){field([AI Use Declaration Statement],priv("ai-disclosure"))}
    else if m("ai_status")=="none"{field([AI Use Declaration Statement],[The authors did not use AI tools in developing this manuscript.])}
  }
  let abstract()={
    let parts=(("abstract-background",[Background]),("abstract-methods",[Method]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or parts.any(p=>has(s(p.first()))){heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()};for (k,l) in parts{pair(l,s(k))}}
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
    field([Lay Summary],s("lay-summary"))
  }
  let body()={
    let b=s("body");let nodes=if has(b){b.at("children",default:(b,))}else{()}
    let i=nodes.position(x=>x.func()==heading and x.depth==1 and lower(number-text(x.body)) in ("methods","method","materials and methods","methodology"))
    if i!=none{nodes.slice(0,i+1).join();field([Ethics approval],priv("ethics"),level:2);field([Consent],priv("consent"),level:2);nodes.slice(i+1).join()}
    else{b;field([Ethics approval],priv("ethics"));field([Consent],priv("consent"))}
    s("tables");s("figures");field([Additional figure legends],s("figure-legends"))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){heading(numbering:none,[References]);if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set figure(numbering:"A1");set math.equation(numbering:"(A1)");s("appendix")
  }
  show footnote.entry:e=>context if not query(<jarid-source-note>).any(x=>x.value==e.note.location()){e}
  let separate(kind)={
    show heading:set heading(bookmarked:false,outlined:false)
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<jarid-source-note>])}
    show figure:f=>if f.kind==kind{context{
      let p=oni-parts(f);if p!=none{pdf.artifact([#metadata((n:if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))},supp:f.supplement,title:p.title,body:p.body,note:p.note,translated:p.translated,footnotes:p.footnotes))<jarid-display>])}
    }}
    show table:t=>if kind==table{pdf.artifact([#metadata((n:none,supp:[Table],title:none,body:t,note:none,translated:none,footnotes:none))<jarid-display>])}
    pdf.artifact([#s("body")#s("tables")#s("figures")#s("appendix")])
  }
  let replay()=context for (i,p) in query(<jarid-display>).map(x=>x.value).enumerate(){
    if i>0{pagebreak(weak:true)}
    if p.n!=none or has(p.title){block(width:100%,sticky:true,[*#p.supp #p.n.* #p.title])}
    p.body;if has(p.translated){p.translated};if has(p.note){p.note};p.footnotes
  }
  let supplement()={title();field([Supporting information],s("supplementary"));if mode=="supplement"{refs()}}
  if mode=="author-details"{title();identities();declarations(full:true)}
  else if mode=="cover"{title();if named{field([Cover letter],s("cover-letter"));identities()}}
  else if mode=="figures"{separate(image);replay()}
  else if mode=="tables"{separate(table);replay()}
  else if mode=="supplement"{supplement()}
  else{
    if named{title();identities();if has(meta.title){pagebreak(weak:true)}}
    title();abstract();body();appendix();declarations();refs()
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supplement()}
      if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
    }else{
      if has(s("supplementary")){[Supporting information is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}
    }
  }
}
