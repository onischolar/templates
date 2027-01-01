#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
  let alt-line(body,title)=block(width:100%,above:4pt,align(left,[*Alt text:* #let values=meaningful-alt(body,title);#if values.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{values.join("; ")}]))
  show footnote:f=>context{pdf.artifact([#metadata(f.location())<aotj-source-note>]);[ (#f.body)]}
  let native-table-notes(body,note,after:none,index:none)={
    if index==none{counter("aotj-table-index").step()}
    context{
      let table-id=if index==none{counter("aotj-table-index").get().first()}else{index}
      counter("aotj-note").update(0)
      {
        show footnote:f=>{
          counter("aotj-note").step()
          context{
            let mark=numbering("a",counter("aotj-note").get().first())
            [#super(mark)#metadata((loc:f.location(),table:table-id,mark:mark,body:f.body))<aotj-table-note>]
          }
        }
        body
      }
      if after!=none{after}
      if note!=none{block(note)}
      context for item in query(<aotj-table-note>).filter(x=>x.value.table==table-id){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(5pt,weak:true)}
      native-table-notes(p.body,p.note,after:if p.above{none}else{p.captions})
    }else{oni-figure-layout(p);if p.kind==image{alt-line(p.body,p.title)}}
  })
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let mode=m("document_mode",default:"main")
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,lang:"en",region:"AU",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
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
    pair([Postal address],m("correspondence_address"));pair([Telephone],m("correspondence_phone"));pair([Running title],m("short_title"))
    s("contact-details")
  }
  let declarations(full:false)={
    if named{field([Acknowledgments],s("acknowledgements"));field([Author contributions],s("author-contributions"))}
    if has(priv("funding")){field([Funding],priv("funding"))}else if named and m("funding_status")=="none"{field([Funding],[This research received no specific grant from any funding agency in the public, commercial, or not-for-profit sectors.])}
    if has(priv("conflict-of-interest")){field([Conflict of Interest Statement],priv("conflict-of-interest"))}
    else if named and m("conflict_status")=="none"{field([Conflict of Interest Statement],[The authors have no conflict of interest to declare])}
    field([Data Availability Statement],priv("data-availability"))
    if full{field([Ethics approval],priv("ethics"));field([Consent],priv("consent"));field([Positionality statement],priv("positionality"))}
    field([Permissions],priv("permissions"))
    if has(priv("ai-disclosure")){field([AI Use Declaration Statement],priv("ai-disclosure"))}
    else if m("ai_status")=="none"{field([AI Use Declaration Statement],[The authors did not use AI tools in developing this manuscript.])}
  }
  let abstract()={
    let parts=(("abstract-introduction",[Introduction]),("abstract-methods",[Methods]),("abstract-consumer-involvement",[Consumer and Community Involvement]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
    if has(s("abstract")) or parts.any(p=>has(s(p.first()))){heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()};for (k,l) in parts{pair(l,s(k))}}
    pair([Clinical trial registration],s("trial-registration"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
    field([Plain language summary],s("plain-language-summary"))
    field([Key Points for Occupational Therapy],s("key-points"))
  }
  let body()={
    let b=s("body");let nodes=if has(b){b.at("children",default:(b,))}else{()}
    let i=nodes.position(x=>x.func()==heading and x.depth==1 and lower(number-text(x.body)) in ("methods","method","materials and methods","methodology"))
    if i!=none{nodes.slice(0,i+1).join();field([Ethics approval],priv("ethics"),level:2);field([Consent],priv("consent"),level:2);field([Positionality statement],priv("positionality"),level:2);nodes.slice(i+1).join()}
    else{b;field([Ethics approval],priv("ethics"));field([Consent],priv("consent"));field([Positionality statement],priv("positionality"))}
    s("tables");s("figures");field([Additional figure legends],s("figure-legends"))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){heading(numbering:none,[References]);if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set figure(numbering:"A1");set math.equation(numbering:"(A1)");s("appendix")
  }
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<aotj-source-note>).any(x=>x.value==e.note.location()) and not query(<aotj-table-note>).any(x=>x.value.loc==e.note.location()){e}
  let separate(kind)={
    show heading:set heading(bookmarked:false,outlined:false)
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<aotj-source-note>])}
    show figure:f=>if f.kind==kind{context{
      let p=oni-parts(f);if p!=none{pdf.artifact([#metadata((n:if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))},supp:f.supplement,title:p.title,body:p.body,note:p.note,translated:p.translated,footnotes:p.footnotes))<aotj-display>])}
    }}
    show table:t=>if kind==table{pdf.artifact([#metadata((n:none,supp:[Table],title:none,body:t,note:none,translated:none,footnotes:none))<aotj-display>])}
    pdf.artifact([#s("body")#s("tables")#s("figures")#s("appendix")])
  }
  let replay()=context for (i,p) in query(<aotj-display>).map(x=>x.value).enumerate(){
    if i>0{pagebreak(weak:true)}
    if p.n!=none or has(p.title){block(width:100%,sticky:true,[*#p.supp #p.n.* #p.title])}
    if mode=="tables"{native-table-notes(p.body,p.note,index:i);if has(p.translated){p.translated}}else{p.body;if has(p.translated){p.translated};if has(p.note){p.note};p.footnotes}
    if p.supp==[Figure]{alt-line(p.body,p.title)}
  }
  let supplement()={title();field([Supporting information],s("supplementary"));if mode=="supplement"{refs()}}
  if mode=="author-details"{title();identities();declarations(full:true)}
  else if mode=="cover"{title();if named{field([Cover letter],s("cover-letter"));field([Declaration of use of artificial intelligence],s("ai-cover-disclosure"));identities()}}
  else if mode=="figures"{separate(image);replay()}
  else if mode=="tables"{separate(table);replay()}
  else if mode=="supplement"{supplement()}
  else{
    if named{title();identities();if has(meta.title){pagebreak(weak:true)}}
    title();abstract();body();appendix();declarations();refs()
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supplement()}
      if named and (has(s("cover-letter")) or has(s("ai-cover-disclosure"))){pagebreak(weak:true);field([Cover letter],s("cover-letter"));field([Declaration of use of artificial intelligence],s("ai-cover-disclosure"))}
    }else{
      if has(s("supplementary")){[Supporting information is supplied separately.];parbreak()}
      if named and (has(s("cover-letter")) or has(s("ai-cover-disclosure"))){[The cover letter is supplied separately.];parbreak()}
    }
  }
}
