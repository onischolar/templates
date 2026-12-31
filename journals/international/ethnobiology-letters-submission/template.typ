#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in,right:.5in))
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","ethics","consent-participate","ai-declaration","transparency","permissions","funding","conflicts"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let graphics-separate=true
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","cover","manuscript","final")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false)
    let rt=g("short_title")
    if not has(rt){
      let short=""
      for w in str(meta.title).split(" "){
        let candidate=if short==""{w}else{short+" "+w}
        if candidate.len()>50{break}
        short=candidate
      }
      rt=short
    }
    grid(columns:(1fr,auto),column-gutter:12pt,if has(rt){upper(rt)}else{[]},str(counter(page).get().first()))
  },footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:false),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(weight:"regular",style:"normal")
  show heading.where(level:4):set align(left)
  show heading.where(level:5):set align(left)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt)
  show table:set text(font:("Calibri",)+latin-sans,size:10pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
  set table(inset:(x:4pt,y:.03in))
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote.entry(separator:none)
  show footnote.entry:none
  let notes-counter=counter("ebl-notes")
  show footnote:f=>context{notes-counter.step();context{let n=notes-counter.get().first();[#super(str(n))#metadata((n:n,body:f.body))<ebl-note>]}}
  let notes()=context{
    let entries=query(<ebl-note>).map(x=>x.value)
    if entries.len()>0 or available("endnotes"){
      heading(level:2,numbering:none)[Notes]
      for x in entries{block([#super(str(x.n))#x.body])}
      s("endnotes")
    }
  }
  let table-body(body)=context{
    let start=here()
    counter("ebl-table-notes").update(0)
    {
      show footnote:f=>{counter("ebl-table-notes").step();context{let n=counter("ebl-table-notes").get().first();[#super(str(n))#metadata((n:n,body:f.body))<ebl-table-note>]}}
      body
    }
    context for x in query(selector(<ebl-table-note>).after(start).before(here())){block([#super(str(x.value.n)) #x.value.body])}
  }
  let head(t)=heading(numbering:none,t)
  let sect(t,k)=if available(k){head(t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(left,strong(meta.title)))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",size:10pt,t))
  let wordcounts()={}
  let has-abstract=available("abstract") or available("abstract-other")
  let keywords()=if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  let abs()=if has-abstract or available("body"){head([Abstract]);{set par(first-line-indent:0pt);s("abstract")};if available("abstract-other"){heading(level:2,numbering:none,if has(g("abstract_other_heading")){g("abstract_other_heading")}else{[Abstract (second language)]});s("abstract-other")}}
  let transparency()={
    if available("transparency") or available("data-availability"){
      head([Transparency and Openness Statement]);s("transparency")
      if available("data-availability"){parbreak();s("data-availability")}
    }
  }
  let titlepage()={
    title()
    if named{
      let aff(x)=x.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let units=authors.map(aff).flatten().dedup()
      block(width:100%,align(center,authors.map(x=>{
        [#x.name#if units.len()>1{super(aff(x).map(u=>numbering("a",units.position(y=>y==u)+1)).join(","))}#if x.at("corresponding",default:false){super("*")}]
      }).join([, ])))
      for (i,u) in units.enumerate(){block(width:100%,align(center,[#if units.len()>1{super(numbering("a",i+1))} #u]))}
      for x in authors{
        let details=(("Postal address",x.at("address",default:"")),("Present address",x.at("present_address",default:"")),("Telephone",x.at("phone",default:"")),("Email",x.at("email",default:"")),("ORCID",x.at("orcid",default:"")))
        if x.at("corresponding",default:false) or details.any(z=>has(z.last())){
          block([#x.name#if x.at("corresponding",default:false){[ (Corresponding author)]}: #details.filter(z=>has(z.last())).map(z=>[#z.first(): #z.last()]).join([; ])])
        }
      }

      if available("author-note"){head([Author Note]);s("author-note")}
      if available("biography"){heading(level:2,numbering:none)[Author biographies];s("biography")}

    }
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true);head([References Cited])
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let bodyflow(x)=if has(x){
    let p=if x.has("children"){x.children}else{(x,)}
    let first=p.position(y=>y.func()==heading)
    let txt(y)=if y.func()==text{y.text}else if y.has("children"){y.children.map(txt).join("")}else if y.has("body"){txt(y.body)}else{""}
    let p=if first!=none and lower(txt(p.at(first).body))=="introduction"{p.slice(0,first)+p.slice(first+1)}else{p}
    oni-run-in-headings(p.join(),levels:(4,5))
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:true, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let descriptions=graphic-alt(if p==none{f.body}else{p.body}).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(left,strong([\[Place Table #n here\]])))}
          else{block(width:100%,above:6pt,below:6pt,align(left,strong([\[Place Figure #n here\]])))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(left,strong([\[Place table here\]])))}
      ])
      if source-only{
        show selector(text).or(raw,line,heading,ref,math.equation,list,enum,parbreak,pagebreak):none
        show quote:q=>q.body
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind,break-first:true,show-body:true)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if show-body and (break-first or i>0){pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if r.n!=none{
        block(width:100%,above:0pt,below:15.6pt,sticky:true,strong([#r.supplement #r.n]))
        if r.title!=none{block(width:100%,below:15.6pt,sticky:true,emph(r.title))}
      }
      if show-body{if kind==table{table-body(r.body)}else{align(center,r.body)}}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
      if kind==image and not show-body and has(r.alt){block([Alt text: #r.alt])}
    }
  }
  let appendix(source-only:false)=if available("appendix"){
    if not source-only{pagebreak(weak:true);head([Appendix])}
    counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0)
    set figure(numbering:n=>[A#n]);if source-only{capture(s("appendix"),source-only:true,tables:false,images:true)}else{capture(s("appendix"),tables:true,images:true)}
  }
  let codeblock()=if available("code"){set text(font:("Courier New",)+mono-stack,size:8pt);show raw:set text(font:("Courier New",)+mono-stack,size:8pt);s("code")}
  if mode=="title"{titlepage();return}
  if mode=="cover"{title();if named{sect("Cover letter","cover-letter")};return}
  if mode=="supplement"{title();sect("Supplementary material","supplement");return}
  if mode=="code"{codeblock();return}
  if mode in ("figures","legends"){
    capture({s("body");s("tables");s("figures")},source-only:true,tables:false,images:true)
    appendix(source-only:true)
    if mode=="legends"{head([Figure captions]);s("figure-legends")}
    deferred(image,break-first:false,show-body:mode=="figures");return
  }
  if named{titlepage();if has-abstract or available("body"){pagebreak(weak:true)}}else{title()}
  abs();keywords()
  if available("supplement"){block([Supplementary Files available at ojs.ethnobiology.org/index.php/ebl.])}
  capture({bodyflow(s("body"));s("tables");s("figures")})
  appendix()
  notes()
  if named{sect("Acknowledgments","acknowledgements")}
  if available("body") or ("permissions","funding","conflicts","ai-declaration").any(available){
    heading(level:2,numbering:none)[Declarations]
    for (lab,k) in (([Permissions],"permissions"),([Sources of Funding],"funding"),([Conflicts of Interest],"conflicts"),([AI Disclosure],"ai-declaration")){
      block([#lab: #s(k)])
    }
  }
  if named{sect("Author contributions","author-contributions")}
  sect("Ethics statement","ethics");sect("Informed consent","consent-participate");sect("Data availability","data-availability")
  refs()
  if available("supplement"){block([Supplementary Files are linked to the online version of the paper at ojs.ethnobiology.org/index.php/ebl.])}
  context if query(<submission-art>).any(m=>m.value.kind==image) or available("figure-legends"){
    pagebreak(weak:true);head([Figure captions]);s("figure-legends")
    deferred(image,break-first:false,show-body:mode!="final")
  }
  deferred(table)
  if mode=="complete"{sect("Supplementary material","supplement");if available("code"){pagebreak(weak:true);codeblock()};if named{sect("Cover letter","cover-letter")}}
}
