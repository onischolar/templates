#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  let s(k)=slots.at(if meta.is_blind and k in ("consent","open-research","data-availability","competing-interests","permission-to-reproduce","trial-registration","ai-declaration") {k+"-blind"} else {k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind and mode in ("complete","main","title","cover-letter")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:"1",numbering-scope:"document",number-clearance:8pt) if g("line_numbers",d:true) and mode in ("main","complete")
  show selector(figure).or(footnote.entry).or(raw):set par.line(numbering:none)
  show table:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:10pt,below:6pt)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:10pt,style:"italic")
  
  set math.equation(numbering:"(1)",supplement:[Eq.])
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:5pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show footnote:f=>[ (#f.body)]
  show footnote.entry:none
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  let table-body(body,after:none,note:none)={
    block(width:100%,breakable:true,align(center,body))
    after
    if note!=none{block(width:100%,above:4pt,align(left,note))}
  }
  show: oni-figures.with(layout: parts=>{
    if parts.kind==table{
      parts.words
      if parts.above{parts.captions;v(6pt,weak:true)}
      table-body(parts.body,after:if not parts.above{v(6pt,weak:true)+parts.captions},note:parts.note)
    }else{
      oni-figure-layout(parts)
    }
  })
  let section(k,label)=if has(s(k)){heading(numbering:none,outlined:false,label);s(k);parbreak()}
  let bib()={
    let b=s("bibliography");let m=s("bib_manual")
    if has(b) or has(m){
      heading(numbering:none,outlined:false)[References]
      if has(b){render-bib(b,size:12pt,leading:6pt,entry-spacing:6pt,hanging-indent:18pt)}else{m}
    }
  }
  let appendix()={
    heading(numbering:none,outlined:false)[Appendix S1]
    context{
      let saved=(counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)).map(c=>(c,c.get()))
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      s("appendix")
      section("supporting-information","Supporting information")
      section("supporting-panels","Supporting panels")
      for (c,n) in saved{c.update(n)}
    }
  }
  let conflicts()={
    heading(numbering:none,outlined:false)[Conflict of interest]
    if has(s("competing-interests")){s("competing-interests")}else if g("no_competing_interests",d:false){[The authors declare no conflicts of interest.]}
    parbreak()
  }
  let title()={
    if has(meta.title){block(width:100%,above:6pt,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    if authors.len()>0{
      block(width:100%,names)
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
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
    heading(numbering:none,outlined:false)[Open Research]
    s("open-research")
    if has(s("data-availability")){if has(s("open-research")){parbreak()};s("data-availability")}

  }
  let summary()={
    section("abstract","Abstract")
    if g("article_type",d:"research") in ("review","concepts") or has(s("in-a-nutshell")){
      heading(numbering:none,outlined:false)[In a nutshell]
      s("in-a-nutshell");parbreak()
    }
    let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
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
        block(width:100%,above:6pt,below:6pt)[
          #if f.kind==image and mode=="main" and separate-figures{
            [#f.supplement #n: #oni-export-notice("Figure artwork is submitted separately.", "图件另行提交。", "圖件另行提交。")]
          }else{none}
        ]
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<submission-collected>])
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
      if legends and not has(s("figure-legends")){heading(numbering:none,outlined:false)[Figure captions]}
      for (i,x) in items.enumerate(){
        let caption=if x.n!=none or x.title!=none{[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}]}
        if not legends and (i>0 or mode not in ("figures","tables")){pagebreak(weak:true)}
        if k==table{
          if caption!=none{block(width:100%,below:6pt,sticky:true,caption);parbreak()}
          table-body(x.body,note:x.note)
        }else{
          if not legends{align(center,x.body)}
          if not picture-only and caption!=none{block(width:100%,above:6pt,caption)}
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
  if mode=="cover-letter" and named{
    section("cover-letter","Cover letter")
    conflicts()
  }
  if mode in ("complete","main"){
    title()
    if has(s("body")) or has(s("abstract")){if named and has(meta.title){pagebreak(weak:true)}}
    let body-matter()={summary();s("body");parbreak()}
    if mode=="main"{capture-art(body-matter())}else{body-matter()}
    if named{section("acknowledgements","Acknowledgments");section("funding","Funding");section("author-contributions","Author contributions");section("ethics-statement","Ethics approval");section("author-note","Author note")}
    section("ai-declaration","Use of Artificial Intelligence")
    section("consent","Consent")
    section("trial-registration","Trial registration")
    section("permission-to-reproduce","Permissions")
    if mode=="complete"{conflicts()}
    else if has(s("competing-interests")) or g("no_competing_interests",d:false){block[Conflict of interest is declared separately in the cover letter.]}
    bib()
    if mode=="main"{
      if has(s("tables")){capture-art(s("tables"),markers:false)}
      if has(s("figures")){capture-art(s("figures"),markers:false)}
      section("figure-legends","Figure captions")
      deferred(image,legends:true)
      deferred(table)
      section("panels","Panels")
    }else{
      s("tables");s("figures");section("figure-legends","Figure captions")
      section("panels","Panels")
    }
    if has(s("appendix")) or has(s("supporting-information")) or has(s("supporting-panels")){
      if mode=="complete"{appendix()}else{block[Supporting information is supplied separately as Appendix S1.]}
    }
  }
  if mode in ("figures","tables"){
    set page(numbering:none)
    capture-art(s("abstract"),source-only:true)
    capture-art(s("body"),source-only:true)
    capture-art(s("figures"),source-only:true)
    capture-art(s("tables"),source-only:true)
    if mode=="figures"{deferred(image)}else{deferred(table)}
  }
  if mode=="supplement"{
    appendix()
    bib()
  }
}
