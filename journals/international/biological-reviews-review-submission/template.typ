#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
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
  let present(a)=has(a.at("present_address",default:"")) or (has(g("present_address")) and a.name==g("present_address_author"))
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if g("line_numbers",d:true) and mode in ("complete","main")
  show selector(figure).or(footnote.entry).or(raw):set par.line(numbering:none)
  let levels=("I.","(1)","(a)","(i)","(A)","(1)")
  set heading(numbering:(..ns)=>numbering(levels.at(calc.min(ns.pos().len()-1,levels.len()-1)),ns.pos().last()))
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:24pt,below:15.6pt)
  show heading.where(level:1):set text(size:13pt,weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:10pt,style:"italic")
  
  set math.equation(numbering:"(1)",number-align:left,supplement:[Eq.])
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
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
      oni-figure-layout(parts)
    }
  })
  let section(k,label)=if has(s(k)){heading(label);s(k);parbreak()}
  let bib()={
    let b=s("bibliography");let m=s("bib_manual")
    if has(b) or has(m){
      heading[References]
      if has(b){render-bib(b,size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}else{m}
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
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0 {contacts=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      let names=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a in contacts{super("*")}#if present(a){super("†")}#if a.at("equal_contribution",default:false){super("‡")}]).join([, ])
      block(width:100%,names)
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for a in contacts{
        block(width:100%,[#strong[Corresponding author:] #a.name#if has(a.at("email",default:"")){[, #a.email]}])
      }
      if has(g("correspondence_address")){block(width:100%,g("correspondence_address"))}
      if has(g("telephone")){block(width:100%,[Telephone: #g("telephone")])}
      for a in authors.filter(present){
        let addr=if has(a.at("present_address",default:"")){a.present_address}else{g("present_address")}
        block(width:100%,[#super("†") Present address (#a.name): #addr])
      }
      if has(g("present_address")) and not authors.any(present){block(width:100%,[Present address: #g("present_address")])}
      if authors.any(a=>a.at("equal_contribution",default:false)){block(width:100%,[#super("‡") Authors contributed equally to this work.])}
      if has(s("present-address")){s("present-address")}
      for a in authors{if has(a.at("orcid",default:"")){block(width:100%,[#a.name: ORCID #a.orcid])}}
    }
    if has(g("word_count")){block(width:100%,[Word count: #g("word_count")])}
  }
  let summary()={
    if has(s("abstract")){heading(numbering:none,outlined:false)[Abstract];s("abstract");parbreak()}
    if terms.len()>0{block(width:100%,[#strong[Keywords:] #terms.join(", ")])}
  }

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
          #if f.kind==image and mode=="main"{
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
      if legends{heading(numbering:none,outlined:false)[Figure legends]}
      for (i,x) in items.enumerate(){
        let caption=if x.n!=none or x.title!=none{[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}]}
        if not legends and (i>0 or mode not in ("figures","tables")){pagebreak(weak:true)}
        if k==table{
          if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
          table-body(x.body,note:x.note)
        }else{
          if not legends{align(center,x.body)}
          if not picture-only and caption!=none{block(width:100%,above:if legends{15.6pt}else{6pt},caption)}
        }
        if not picture-only{
          if x.translated!=none{block(x.translated)}
          if k!=table{if x.note!=none{block(x.note)};x.footnotes}
        }
      }
    }
  }

  if mode=="title"{title()}
  let cover-fields=(("cover-why-now","Why this review is needed now"),("cover-novel-insights","Contribution beyond the existing literature"),("cover-broad-readership","Accessibility and breadth of appeal"),("suggested-referees","Suggested referees"))
  let cover()={
    if has(s("cover-letter")){s("cover-letter")}
    for (k,t) in cover-fields{section(k,t)}
  }
  if mode=="cover-letter"{title();cover()}
  if mode in ("complete","main"){
    title()
    if has(s("body")) or has(s("abstract")){if named and has(meta.title){pagebreak(weak:true)}}
    capture-art(summary())
    if has(s("body")) or has(s("conclusion")){outline(title:[Contents],depth:6,indent:1.5em)}
    let conclusions()=if has(s("conclusion")){
      let content=s("conclusion")
      let nodes=content.fields().at("children",default:(content,))
      if nodes.any(n=>n.func()==enum){content}
      else{
        let points=nodes.split(parbreak()).filter(part=>part.len()>0)
        if points.len()>0{enum(..points.map(p=>p.join()))}
      }
    }
    if has(s("body")){
      let nodes=s("body").fields().at("children",default:(s("body"),))
      let is-conclusion(h)=h.func()==heading and lower(number-text(h.body)) in ("conclusion","conclusions")
      show heading.where(level:1):h=>{h;if nodes.any(is-conclusion) and is-conclusion(h){conclusions()}}
      capture-art(s("body"))
      if has(s("conclusion")) and not nodes.any(is-conclusion){heading[Conclusions];conclusions()}
    }else if has(s("conclusion")){heading[Conclusions];conclusions()}
    if named{
      section("author-contributions","Author contributions")
      section("funding","Funding")
      section("ethics-statement","Ethics approval")
      section("declaration","Declaration")
      section("acknowledgements","Acknowledgments")
    }
    section("competing-interests","Conflict of interest")
    section("data-availability","Data availability")
    section("consent","Consent")
    section("ai-declaration","AI disclosure")
    bib()
    if has(s("appendix")){capture-art(appendix())}
    if has(s("tables")){capture-art(s("tables"),markers:false)}
    if has(s("figures")){capture-art(s("figures"),markers:false)}
    deferred(table)
    section("figure-legends","Figure legends")
    if mode=="main"{pagebreak(weak:true);deferred(image,legends:true)}
    else{deferred(image)}
    if named and (has(s("cover-letter")) or cover-fields.any(p=>has(s(p.first())))){
      if mode=="complete"{pagebreak(weak:true);cover()}else{block(width:100%)[Cover letter is supplied separately.]}
    }
    if has(s("supporting-information")){
      if mode=="complete"{section("supporting-information","Supplementary material")}
      else{block(width:100%,oni-export-notice("Supplementary material is supplied separately.", "补充材料另行提交。", "補充材料另行提交。"))}
    }
  }
  if mode in ("figures","legends"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    capture-art(s("abstract"),source-only:true)
    capture-art(s("body"),source-only:true)
    capture-art(s("conclusion"),source-only:true)
    if has(s("appendix")){capture-art(appendix(),source-only:true)}
    capture-art(s("figures"),source-only:true)
    capture-art(s("tables"),source-only:true)
    deferred(image,legends:mode=="legends",picture-only:mode=="figures")
  }
  if mode=="supplement"{
    if has(meta.title){block(width:100%,text(size:14pt,weight:"bold",meta.title))}
    section("supporting-information","Supplementary material")
    if has(s("supporting-information")){bib()}
  }
}
