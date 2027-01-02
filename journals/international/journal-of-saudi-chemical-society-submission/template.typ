#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:10pt,bottom-edge:0pt)
  set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show selector(heading.where(level:4)).or(heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set block(above:12pt,below:7pt,sticky:true)
  show heading.where(level:2):set text(size:10pt,weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let field(l,v)=if has(v){heading(numbering:none,l);v;parbreak()}
  let title()={
    block(width:100%,sticky:true,below:15.6pt,text(size:12pt,weight:"bold",meta.title))
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>{
        let mark=units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(",")
        [#a.name#if has(mark){super(mark)}#if a.at("present_address",default:"")!=""{footnote(numbering:n=>[],[Present address: #a.present_address])}#if a.at("corresponding",default:false){super("*")}]
      }).join(", "))
      for (i,u) in orgs.enumerate(){block([#super(numbering("a",i+1)) #u])}
      let ca=authors.filter(a=>a.at("corresponding",default:false))
      if ca.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));ca=e.slice(0,calc.min(1,e.len()))}
      for a in authors{
        if has(a.at("email",default:"")){pair(if a in ca{[Corresponding author]}else{[Email]},[#a.name — #a.email])}
        if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){pair([Address],[#a.name — #a.address])}
        if has(a.at("orcid",default:"")){pair([ORCID],[#a.name — #a.orcid])}
      }
    }
    if named{
      if has(s("acknowledgements")){heading(numbering:none)[Acknowledgments];s("acknowledgements")}
      s("author-note")
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:5pt,entry-spacing:5pt,hanging-indent:18pt)}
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
  let capture(content,source-only:false,images-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      if images-only and f.kind==table{f;return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let item=if p==none{(kind:f.kind,n:n,supplement:f.supplement,body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:())}
      else{(kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes)}
      pdf.artifact([#metadata(item)<jscs-art>])
      if not source-only{block(width:100%,above:6pt,below:6pt,[#item.supplement #item.n is supplied separately.])}
    }
    show table:t=>{
      if images-only{t;return}
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:()))<jscs-art>])
      if not source-only{block[Uncaptioned table is supplied separately.]}
    }
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jscs-source-note>])}
      content
    }else{content}
  }
  show footnote.entry:e=>context if not query(<jscs-note>).any(m=>m.value.loc==e.note.location()) and not query(<jscs-inline-note>).any(m=>m.value==e.note.location()) and (mode not in ("figures","tables","captions") or not query(<jscs-source-note>).any(m=>m.value==e.note.location())){e}
  let note-symbol(n)=numbering("a",n)
  let table-body(content)=context{
    let start=here()
    counter("jscs-local-note").update(0)
    {
      show footnote:f=>{
        counter("jscs-local-note").step()
        context{
          let k=note-symbol(counter("jscs-local-note").get().first())
          [#super(k)#metadata((mark:k,loc:f.location(),body:f.body))<jscs-note>]
        }
      }
      content
    }
    context{
      let notes=query(selector(<jscs-note>).after(start).before(here()))
      for m in notes{block(width:100%,above:3pt,[#super(m.value.mark) #m.value.body])}
      if notes.len()>0{counter(footnote).update(n=>n - notes.len())}
    }
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{if p.number!=none{block(width:100%,sticky:true,[#strong(p.number) #p.title]);if p.translated!=none{p.translated}}else{p.captions};v(5pt,weak:true)}
      table-body(p.body)
      if not p.above{v(5pt,weak:true);if p.number!=none{block(width:100%,[#strong(p.number) #p.title])}else{p.captions}}
      if p.note!=none{block(width:100%,above:3pt,p.note)}
    }else if p.kind==image{p.words;p.body;v(5pt,weak:true);if p.number!=none{block(width:100%,[#strong(p.number) #p.title])}else{p.captions};if p.translated!=none{p.translated};if p.note!=none{p.note};p.footnotes}else{oni-figure-layout(p)}
  })
  let inline-notes(content)={
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<jscs-inline-note>]);[ (#f.body)]}
    content
  }
  let export-art(kind:none,legends:false)=context{
    let items=query(<jscs-art>).map(x=>x.value).filter(x=>kind==none or x.kind==kind)
    for (i,p) in items.enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if not legends and p.kind==table and has(p.title){block(width:100%,sticky:true,[#strong([#p.supplement #p.n]) #p.title])}
      if not legends{if p.kind==table{table-body(p.body)}else{align(center,p.body)}}
      if (legends or p.kind==image) and has(p.title){block(width:100%,above:5pt,[#strong([#p.supplement #p.n]) #p.title])}
      if has(p.translated){block(p.translated)}
      if has(p.note){block(p.note)}
      if not legends and p.kind!=table{p.footnotes}
    }
  }
  let body()={
    let doc=s("body")
    let items=if has(doc){doc.at("children",default:(doc,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and lower(number-text(x.body)) in ("methods","method","materials and methods","methodology"))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    if stop!=none{oni-run-in-headings(items.slice(0,stop).join(),levels:range(4,11));field([AI disclosure],safe("ai-declaration"));oni-run-in-headings(items.slice(stop).join(),levels:range(4,11))}else{oni-run-in-headings(doc,levels:range(4,11));if has(safe("ai-declaration")){field([AI disclosure],safe("ai-declaration"))}}
    s("tables");s("figures");if has(s("appendix")){appendix()}
  }
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    capture(body(),source-only:true)
    export-art(kind:if mode=="figures"{image}else if mode=="tables"{table}else{none},legends:mode=="captions")
    if mode=="captions"{s("figure-legends")}
    return
  }
  if mode=="cover"{title();if named{field([Cover letter],s("cover-letter"))};return}
  if mode=="declarations"{title();field([Competing interests],safe("competing-interests"));field([Funding],safe("funding"));field([Author contributions],safe("author-contributions"));field([Data availability],safe("data-availability"));return}
  let abstract-fields()={
    field([Abstract],s("abstract"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
  }
  if mode=="title"{
    title()
    if named{
      field([Funding],s("funding"))
      field([Author Contributions],s("author-contributions"))
    }
    abstract-fields()
    return
  }
  if mode=="appendix"{appendix();refs();return}
  let supplement()={
    block(width:100%,sticky:true,below:8pt,text(size:16pt,weight:"bold",meta.title))
    block([Journal of Saudi Chemical Society])
    if named and authors.len()>0{
      block(authors.map(a=>a.name).join(", "))
      let ca=authors.filter(a=>a.at("corresponding",default:false))
      if ca.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));ca=e.slice(0,calc.min(1,e.len()))}
      for a in ca{pair([Corresponding author],[#a.name — #units(a).join(", ") #if has(a.at("email",default:"")){a.email}])}
    }
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Supporting information],s("supplementary"))
  }
  if mode=="supplement"{supplement();refs();return}
  title()
  counter(footnote).update(0)
  set par.line(numbering:"1",numbering-scope:"document",number-align:left) if g("line_numbers",d:false)
  abstract-fields()
  if mode=="initial"{capture(body(),images-only:true)}else{body()}
  let declarations=( ("funding",[Funding]),("competing-interests",[Competing interests]),("ethics",[Ethics approval]),("consent",[Consent]),("permission",[Permission]),("data-availability",[Data availability]),("materials-availability",[Materials availability]),("code-availability",[Code availability]),("author-contributions",[Author Contributions]) )
  let na=str(g("not_applicable_declarations")).split(regex("\\s*;\\s*"))
  if has(s("body")) or has(s("abstract")) or declarations.any(x=>has(safe(x.first()))){
    heading(numbering:none)[Statements and Declarations]
    for (k,label) in declarations{
      if has(safe(k)) or k in ("funding","competing-interests","data-availability") or k in na or number-text(label) in na{
        heading(level:2,numbering:none,label)
        if has(safe(k)){safe(k)}else if k in na or number-text(label) in na{[Not applicable]}
        parbreak()
      }
    }
  }
  refs()
  if mode=="initial"{context{
    if query(<jscs-art>).any(m=>m.value.kind==table){heading(numbering:none)[Table captions];export-art(kind:table,legends:true)}
    if query(<jscs-art>).any(m=>m.value.kind==image){heading(numbering:none)[Figure legends];export-art(kind:image,legends:true)}
  }}
  field([Additional figure legends],s("figure-legends"))
  field([Online Resource captions],s("supplementary-caption"))
  if mode=="complete"{
    set par.line(numbering:none)
    if has(s("supplementary")){pagebreak(weak:true);supplement()}
    if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")){block[Supporting information is supplied separately.]}
    if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
  }
}
