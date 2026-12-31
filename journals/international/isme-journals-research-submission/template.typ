#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  let s(k)=slots.at(if meta.is_blind and k in ("consent","data-availability","competing-interests") {k+"-blind"} else {k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind and mode in ("complete","main","title","cover-letter")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:6pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if g("line_numbers",d:false) and mode in ("complete","main")
  show selector(figure).or(footnote.entry).or(raw):set par.line(numbering:none)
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
  show footnote.entry: f=>context {
    if not query(<journal-table-note>).any(item=>item.value.loc==f.note.location()) and not query(<journal-hidden-note>).any(m=>m.value==f.note.location()){f}
  }
  let table-body(body,after:none,note:none)={
      counter("journal-table-note").update(0)
      context {
        let start=here()
        {
          show footnote: f=>{
            counter("journal-table-note").step()
            context {
              let mark=numbering("a",counter("journal-table-note").get().first())
              [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body)) <journal-table-note>]
            }
          }
          body
        }
        after
        if note!=none{block(width:100%,above:4pt,align(left,note))}
        context {
          for item in query(selector(<journal-table-note>).after(start).before(here())){
            block(width:100%,above:4pt,align(left,[#super(item.value.mark) #item.value.body]))
          }
        }
      }
  }
  show: oni-figures.with(layout: parts=>{
    if parts.kind==table{
      parts.words
      if parts.above{parts.captions;v(6pt,weak:true)}
      table-body(parts.body,after:if not parts.above{v(6pt,weak:true)+parts.captions},note:parts.note)
    }else{
      alt-layout(parts)
    }
  })
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let bib()={
    let b=s("bibliography");let m=s("bib_manual")
    if has(b) or has(m){
      heading(numbering:none)[References]
      if has(b){render-bib(b,size:12pt,leading:6pt,entry-spacing:6pt,hanging-indent:18pt)}else{m}
    }
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    let children=a.fields().at("children",default:(a,))
    if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:none)[Appendix]}
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:(..ns)=>{let vals=ns.pos();if vals.len()==1{[Appendix #numbering("A",vals.first()).]}else{numbering("A.1",..vals)}},supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first()))#n])
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    show heading.where(level:1): h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    a;parbreak()
  }
  let title()={
    if has(meta.title){block(width:100%,above:6pt,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    if authors.len()>0{
      block(width:100%,names)
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0 {contacts=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      for a in contacts.slice(0,calc.min(1,contacts.len())){
        block(width:100%,[#strong[Corresponding author:] #a.name#if has(a.at("email",default:"")){[, #a.email]}])
      }
      if has(g("correspondence_address")){block(width:100%,g("correspondence_address"))}
      for a in authors{if has(a.at("orcid",default:"")){block(width:100%,[#a.name: ORCID #a.orcid])}}
    }
    if has(g("running_title")){block(width:100%,[#strong[Running head:] #g("running_title")])}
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
        block(width:100%,above:6pt,below:6pt)[
          #if f.kind==image and mode=="main" and separate-figures{
            [#f.supplement #n: #oni-export-notice("Figure artwork is submitted separately.", "图件另行提交。", "圖件另行提交。")]
          }else{[Insert #f.supplement #n here.]}
        ]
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
      if legends{heading(numbering:none)[Figure legends]}
      for (i,x) in items.enumerate(){
        let caption=if x.n!=none or x.title!=none{[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}]}
        if not legends and (i>0 or mode not in ("figures","tables")){pagebreak(weak:true)}
        if k==table{
          if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
          table-body(x.body,note:x.note)
        }else{
          if not legends{align(center,x.body)}
          if not picture-only and caption!=none{block(width:100%,above:6pt,caption)}
          else if picture-only and not separate-figures and x.n!=none{block(width:100%,above:6pt,[#x.supplement #x.n])}
          if not picture-only {alt-line(meaningful-alt(x.body,x.title))}
        }
        if not picture-only{
          if x.translated!=none{block(x.translated)}
          if k!=table{if x.note!=none{block(x.note)};x.footnotes}
        }
      }
    }
  }

  if mode=="title"{title()}
  let cover()={
    section("cover-letter","Cover letter")
    section("cover-importance","Importance and relevance")
    section("cover-originality","Originality and publication status")
    section("cover-competing-interests","Competing interests")
    section("cover-previous-review","Previous review and response")
  }
  let graphical()={
    if has(s("graphical-abstract")){s("graphical-abstract")}
    if has(s("featured-image")){s("featured-image")}
  }
  if mode=="cover-letter"{title();cover()}
  if mode=="graphical-abstract"{set page(numbering:none);set figure(numbering:none);graphical()}
  if mode in ("complete","main"){
    title()
    if has(s("body")) or has(s("abstract")){if named and has(meta.title){pagebreak(weak:true)}}
    capture-art(summary())
    section("lay-summary","Lay summary")
    if has(s("body")){
      capture-art(s("body"));parbreak()
    }
    if named{
      section("author-contributions","Author contributions")
      section("ethics-statement","Ethics approval")
      section("declaration","Declaration")
      section("acknowledgements","Acknowledgments")
      section("funding","Funding")
    }
    heading(numbering:none)[Conflict of Interest]
    if has(s("competing-interests")){s("competing-interests")}else if g("no_competing_interests",d:false){[The authors declare no conflicts of interest.]}
    heading(numbering:none)[Data availability]
    if has(s("data-availability")){s("data-availability")}
    section("consent","Consent")
    section("ai-declaration","AI disclosure")
    bib()
    if has(s("appendix")){if mode=="complete"{capture-art(appendix())}else{[Appendix is supplied with supplementary material.]}}
    if has(s("tables")){capture-art(s("tables"),markers:false)}
    if has(s("figures")){capture-art(s("figures"),markers:false)}
    deferred(table)
    section("figure-legends","Figure legends")
    if mode=="main" and separate-figures{deferred(image,legends:true)}
    else{deferred(image)}
    if mode=="complete"{
      if has(s("graphical-abstract")) or has(s("featured-image")){heading(numbering:none)[Graphical abstract or featured image];{set figure(numbering:none);graphical()}}
      if named {cover()}
    }else if has(s("graphical-abstract")) or has(s("featured-image")){[Graphical abstract or featured image is supplied separately.]}
    if has(s("supplement-summary")){section("supplement-summary","Supplementary file summaries")}
    if has(s("supporting-information")){
      if mode=="complete"{section("supporting-information","Supplementary material")}
      else{block(width:100%,oni-export-notice("Supplementary material is supplied separately.", "补充材料另行提交。", "補充材料另行提交。"))}
    }
  }
  if mode=="figures"{
    set page(numbering:none)
    set footnote.entry(separator:none)
    capture-art(s("abstract"),source-only:true)
    capture-art(s("body"),source-only:true)

    capture-art(s("figures"),source-only:true)
    capture-art(s("tables"),source-only:true)
    deferred(image,picture-only:separate-figures)
  }
  if mode=="supplement"{
    if has(meta.title){block(width:100%,text(size:14pt,weight:"bold",meta.title))}
    section("supplement-summary","Supplementary file summaries")
    section("supporting-information","Supplementary material")
    appendix()
    if has(s("supporting-information")) or has(s("appendix")){bib()}
  }
}
