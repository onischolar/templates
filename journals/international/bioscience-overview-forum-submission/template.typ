#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  let s(k)=slots.at(if meta.is_blind and k in ("consent","data-availability","competing-interests","permission-to-reproduce","trial-registration","ai-declaration") {k+"-blind"} else {k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind and mode in ("complete","main","title","cover-letter","contributions")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
  let primary-contact=authors.find(a=>a.at("corresponding",default:false))
  let names=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if primary-contact!=none and a==primary-contact{super("*")}#if has(g("present_address")) and a.name==g("present_address_author"){super(str(orgs.len()+1))}]).join([, ])
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:25mm,numbering:"1",number-align:right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  show selector(figure).or(footnote.entry).or(raw):set par.line(numbering:none)
  show table:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:20pt,below:15.6pt)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:12pt,style:"italic")
  
  set math.equation(numbering:"(1)",supplement:[Eq.])
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:top+left,fill:none,inset:(x:4pt,y:7.8pt),stroke:(_,y)=>(top:if y==0{.75pt},bottom:if y==0{.5pt}))
  show table.cell:set table.cell(align:top+left)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show footnote:f=>[ (#f.body)]
  show footnote.entry:none
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  let table-body(body,after:none,note:none)={
      counter("journal-table-note").update(0)
      context {
        let start=here()
        {
          show footnote: f=>{
            counter("journal-table-note").step()
            context {
              let i=counter("journal-table-note").get().first()-1
              let mark=numbering("a",i+1)
              [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body)) <journal-table-note>]
            }
          }
          body
        }
        after
        if note!=none{block(width:100%,above:4pt,align(left,note))}
        context {
          for item in query(selector(<journal-table-note>).after(start).before(here())){
            block(width:100%,above:15.6pt,text(size:12pt,align(left,[#super(item.value.mark) #item.value.body])))
          }
        }
      }
  }
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:15.6pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  show: oni-figures.with(layout: parts=>{
    if parts.kind==table{
      parts.words
      if parts.above{parts.captions;v(6pt,weak:true)}
      table-body(parts.body,after:if not parts.above{v(6pt,weak:true)+parts.captions},note:parts.note)
    }else{
      oni-figure-layout(parts)
      if parts.kind==image{alt-line(meaningful-alt(parts.body,parts.title))}
    }
  })
  let section(k,label)=if has(s(k)){heading(numbering:none,outlined:false,label);s(k);parbreak()}
  let bib()={
    let b=s("bibliography");let m=s("bib_manual")
    if has(b) or has(m){
      heading(numbering:none,outlined:false)[References cited]
      if has(b){render-bib(b,size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}else{m}
    }
  }
  let appendix()=if has(s("appendix")){context{
    let saved=(counter(heading),counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)).map(c=>(c,c.get()))
    let a=s("appendix")
    let children=a.fields().at("children",default:(a,))
    if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:none)[Appendix]}
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:(..ns)=>{let vals=ns.pos();if vals.len()==1{[Appendix #numbering("A",vals.first()).]}else{numbering("A.1",..vals)}},supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first())).#n])
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first())).#n)])
    show heading.where(level:1): h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    a;parbreak()
    for (c,n) in saved{c.update(n)}
  }}
  let conflicts()={
    heading(numbering:none,outlined:false)[Conflicts of interest]
    if has(s("competing-interests")){s("competing-interests")}else if g("no_competing_interests",d:false){[None declared.]}
    parbreak()
  }
  let title()={
    if has(meta.title){block(width:100%,above:6pt,below:12pt,text(size:12pt,weight:"bold",meta.title))}
    if authors.len()>0{
      block(width:100%,names)
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      if has(g("present_address")){block(width:100%,[#super(str(orgs.len()+1)) Present address: #g("present_address")])}
      for a in authors{if has(a.at("email",default:"")){block(width:100%,[#a.name: #a.email])}}
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0 {contacts=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      for a in contacts.slice(0,calc.min(1,contacts.len())){
        block(width:100%,[#strong[Corresponding author:] #a.name#if has(a.at("email",default:"")){[, #a.email]}])
      }
      if has(g("correspondence_address")){block(width:100%,g("correspondence_address"))}
      if has(g("telephone")){block(width:100%,[Telephone: #g("telephone")])}
      for a in authors{if has(a.at("orcid",default:"")){block(width:100%,[#a.name: ORCID #a.orcid])}}
    }
    if named and has(g("author_details")){block(width:100%,g("author_details"))}
    if named{
      
    }

  }
  let summary()={
    section("abstract","Abstract")
    if terms.len()>0{block(width:100%,[#strong[Keywords:] #terms.join(", ")])}
  }

  let separate-figures = true
  let capture-art(content, source-only:false, markers:true) = {
    show figure.where(kind:image):set figure(alt:"Figure is collected for its designated output.") if not source-only
    show figure.where(kind:table):set figure(alt:"Table is collected for its designated output.") if not source-only
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p==none{if not source-only{f};return}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<submission-collected>])
      if markers and not source-only{
        block(width:100%,above:6pt,below:6pt,align(center,[Insert #f.supplement #n here.]))
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<submission-collected>#if markers and not source-only{block(width:100%,above:6pt,below:6pt,[Insert unnumbered table here.])}])
    }
    if source-only{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<journal-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let deferred(k, legends:false, picture-only:false)=context {
    let items=query(<submission-collected>).map(m=>m.value).filter(x=>x.kind==k)
    if items.len()>0{
      if legends and not has(s("figure-legends")){heading(numbering:none,outlined:false)[Figure legends]}
      for (i,x) in items.enumerate(){
        let caption=if x.n!=none or x.title!=none{[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}]}
        if not legends and (i>0 or mode not in ("figures","tables")){pagebreak(weak:true)}
        if k==table{
          if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
          table-body(x.body,note:x.note)
        }else{
          if not legends{align(center,x.body)}
          if not picture-only and caption!=none{block(width:100%,above:15.6pt,text(size:12pt,caption))}
          if not picture-only{alt-line(meaningful-alt(x.body,x.title))}
          else if picture-only and not separate-figures and x.n!=none{block(width:100%,above:6pt,[#x.supplement #x.n])}
        }
        if not picture-only{
          if x.translated!=none{block(x.translated)}
          if k!=table{if x.note!=none{block(x.note)};x.footnotes}
        }
      }
    }
  }

  if mode=="title"{title()}
  if mode=="contributions" and named{title();section("author-contributions","Author contributions")}
  if mode=="cover-letter" and named{section("cover-letter","Cover letter")}
  if mode in ("complete","main"){
    title()
    if has(s("body")) or has(s("abstract")){if named and has(meta.title){pagebreak(weak:true)}}
    let body-matter()={
      summary()
      let b=s("body")
      let chapters=if has(b){b.fields().at("children",default:(b,))}else{()}
      let is-method(c)=c!=none and c.func()==heading and lower(number-text(c.body)) in ("methods","method","materials and methods","methodology")
      let start=chapters.position(is-method)
      if has(s("data-availability")) and start!=none {
        let level=chapters.at(start).fields().at("depth",default:1)
        let following=chapters.slice(start+1).position(c=>c!=none and c.func()==heading and c.fields().at("depth",default:1)<=level)
        let end=if following==none{chapters.len()}else{start+1+following}
        chapters.slice(0,end).join()
        parbreak()
        block(width:100%,[*Data availability:* #s("data-availability")])
        parbreak()
        chapters.slice(end).join()
      }else{b;section("data-availability","Data availability")}
      parbreak()
    }
    capture-art(body-matter())
    if named{section("acknowledgements","Acknowledgments");section("funding","Funding");section("ethics-statement","Ethics approval");section("permission-to-reproduce","Permission to reproduce material");section("author-note","Author note")}
    if has(s("body")) or has(s("abstract")) or has(s("competing-interests")) or g("no_competing_interests",d:false){conflicts()}
    section("consent","Consent")
    section("ai-declaration","Use of Artificial Intelligence")
    bib()
    if has(s("appendix")){if mode=="main"{block[Appendix material is supplied separately as supplementary material.]}else{capture-art(appendix())}}
    if has(s("tables")){capture-art(s("tables"),markers:false)}
    if has(s("figures")){capture-art(s("figures"),markers:false)}
    deferred(table)
    section("figure-legends","Figure legends")
    if mode=="main"{deferred(image,legends:true)}
    else{deferred(image)}
    if named {section("author-biography","Author biographies")}
    if mode=="complete"{
      if named{section("author-contributions","Author contributions")}
      section("supporting-information","Supplementary material")
      if named{section("cover-letter","Cover letter")}
    }else{
      if named and has(s("author-contributions")){block[Author contributions are supplied as a separate statement.]}
      if has(s("supporting-information")){block[Supplementary material is supplied separately.]}
    }
  }
  if mode in ("figures","tables"){
    capture-art(s("abstract"),source-only:true)
    capture-art(s("body"),source-only:true)
    capture-art(s("figures"),source-only:true)
    capture-art(s("tables"),source-only:true)
    if mode=="figures"{deferred(image)}else{deferred(table)}
  }
  if mode=="supplement"{
    if has(meta.title){block(width:100%,text(size:12pt,weight:"bold",meta.title))}
    if has(s("appendix")){appendix()}
    section("supporting-information","Supplementary material")
    if has(s("supporting-information")) or has(s("appendix")){bib()}
  }
}
