#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"initial")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center,header:context{if counter(page).get().first()>1 and has(g("running_title")){pdf.artifact(align(center,text(size:10pt,g("running_title"))))}})
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let field(l,v)=if has(v){heading(numbering:none,l);v;parbreak()}
  let title()={
    block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",top-edge:1em,meta.title))
    if has(g("running_title")){pair([Running title],g("running_title"))}
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>{
        let mark=units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(",")
        [#a.name#if has(mark){super(mark)}#if a.at("present_address",default:"")!=""{footnote([Present address: #a.present_address])}#if a.at("corresponding",default:false){super("*")}]
      }).join(", "))
      for (i,u) in orgs.enumerate(){block([#super(numbering("a",i+1)) #u])}
      let ca=authors.filter(a=>a.at("corresponding",default:false))
      if ca.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));ca=e.slice(0,calc.min(1,e.len()))}
      if has(g("correspondence_phone")){pair([Phone],g("correspondence_phone"))}
      if has(g("correspondence_fax")){pair([Fax],g("correspondence_fax"))}
      for a in authors{
        if has(a.at("email",default:"")){pair(if a in ca{[Corresponding author]}else{[Email]},[#a.name — #a.email])}
        if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){pair([Address],[#a.name — #a.address])}
        if has(a.at("orcid",default:"")){pair([ORCID],[#a.name — #a.orcid])}
      }
      if has(s("acknowledgements")) or has(s("funding")){
        heading(numbering:none)[Acknowledgments]
        if has(s("acknowledgements")){s("acknowledgements")}
        if has(s("funding")){parbreak();s("funding")}
      }
      s("author-note")
    }
    for (k,l) in (("data-availability",[Data availability]),("competing-interests",[Conflict of interest]),("ethics",[Ethics approval]),("consent",[Consent]),("permission",[Permission]),("trial-registration",[Trial registration])){field(l,safe(k))}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt,hanging-indent:18pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1){heading[Additional material]}
    a
  }
  let capture(content,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let item=if p==none{(kind:f.kind,n:n,supplement:f.supplement,body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:())}
      else{(kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes)}
      pdf.artifact([#metadata(item)<asmbi-art>])
      if not source-only{block(width:100%,above:6pt,below:6pt,if item.kind==table{[#item.supplement #item.n appears after the references.]}else{[#item.supplement #item.n is supplied separately.]})}
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:()))<asmbi-art>])
      if not source-only{block[Uncaptioned table appears after the references.]}
    }
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<asmbi-source-note>])}
      content
    }else{content}
  }
  show footnote.entry:e=>context if not query(<asmbi-note>).any(m=>m.value.loc==e.note.location()) and not query(<asmbi-inline-note>).any(m=>m.value==e.note.location()) and (mode not in ("figures","tables","captions") or not query(<asmbi-source-note>).any(m=>m.value==e.note.location())){e}
  let note-symbol(n)=("†","‡","§","¶").at(calc.rem(n - 1,4)) * (calc.floor((n - 1)/4)+1)
  let table-body(content)=context{
    let start=here()
    counter("asmbi-local-note").update(0)
    {
      show footnote:f=>{
        counter("asmbi-local-note").step()
        context{
          let k=note-symbol(counter("asmbi-local-note").get().first())
          [#super(k)#metadata((mark:k,loc:f.location(),body:f.body))<asmbi-note>]
        }
      }
      content
    }
    context{for m in query(selector(<asmbi-note>).after(start).before(here())){block(width:100%,above:3pt,[#super(m.value.mark) #m.value.body])}}
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(5pt,weak:true)}
      table-body(p.body)
      if not p.above{v(5pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:3pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let inline-notes(content)={
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<asmbi-inline-note>]);[ (#f.body)]}
    content
  }
  let export-art(kind:none,legends:false)=context{
    let items=query(<asmbi-art>).map(x=>x.value).filter(x=>kind==none or x.kind==kind)
    for (i,p) in items.enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if not legends and p.kind==table and has(p.title){block(width:100%,sticky:true,[#strong([#p.supplement #p.n.]) #p.title])}
      if not legends{if p.kind==table{table-body(p.body)}else{align(center,p.body)}}
      if (legends or p.kind==image) and has(p.title){block(width:100%,above:5pt,[#strong([#p.supplement #p.n.]) #p.title])}
      if has(p.translated){block(p.translated)}
      if has(p.note){block(p.note)}
      if not legends and p.kind!=table{p.footnotes}
    }
  }
  let body()={s("body");s("tables");s("figures");if has(s("appendix")){appendix()}}
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    capture(body(),source-only:true)
    export-art(kind:if mode in ("figures","captions"){image}else if mode=="tables"{table}else{none},legends:mode=="captions")
    if mode=="captions"{s("figure-legends")}
    return
  }
  if mode=="cover"{title();if named{field([Cover letter],s("cover-letter"))};return}
  if mode=="title"{title();return}
  if mode=="appendix"{appendix();refs();return}
  let supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Supporting information],s("supplementary"))
  }
  if mode=="supplement"{supplement();if has(s("supplementary-references")){field([References],s("supplementary-references"))}else{refs()};return}
  title()
  if named and authors.len()>0{pagebreak(weak:true)}
  field([Abstract],s("abstract"))
  if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
  if mode=="complete"{body()}else{capture(body())}
  field([Supporting Information],s("supporting-information-list"))
  if (has(s("supplementary")) or has(s("supplementary-references"))) and not has(s("supporting-information-list")){block[Supporting Information is supplied separately.]}
  refs()
  if mode!="complete"{context{
    if query(<asmbi-art>).any(m=>m.value.kind==table){pagebreak(weak:true);heading(numbering:none)[Tables];export-art(kind:table)}
    if query(<asmbi-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figure legends];export-art(kind:image,legends:true)}
  }}
  field([Additional figure legends],s("figure-legends"))
  if mode=="complete"{
    if has(s("supplementary")) or has(s("supplementary-references")){pagebreak(weak:true);supplement();field([References],s("supplementary-references"))}
    if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
  }else{
    if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
  }
}
