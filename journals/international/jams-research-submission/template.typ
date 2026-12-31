#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let available(k)=has(s(k))
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let authors=if meta.is_blind{()}else{meta.authors}
  let describe-a(a)={
    strong(a.name)
    for field in (aff(a),a.at("address",default:""),a.at("email",default:"")){if has(field){linebreak();field}}
  }
  let section(c,k)={
    if available(k){heading(numbering:none,c);s(k);parbreak()}
  }
  let refs(lead:12pt,gap:12pt)={
    if available("bibliography"){
      pagebreak(weak:true)
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:gap)
    }
  }
  let first-title(..args)={
    let c=args.pos().first(default:meta.title)
    if has(c){block(width:100%,above:0pt,below:12pt,sticky:true,align(center,strong(c)))}
  }
  let flow(x,levels:())={
    if has(x){if levels.len()>0{oni-run-in-headings(x,levels:levels)}else{x}}
  }
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:4),heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set block(width:100%,below:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:set text(size:11pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw.where(block:true):oni-raw-block

  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):h=>strong([#h.body ])
  let named-manuscript=false

  let mode=g("document_part",d:"manuscript")
  let named = not meta.is_blind and (((mode in ("title","review-copy","accepted") or named-manuscript)) or mode in ("manuscript",))
  set document(title:if meta.title==""{"Untitled manuscript"}else{meta.title},author:if named{authors.map(a=>a.name)}else{()})
  set page(numbering:"1",number-align:top+right)
  let ident()={
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors{
      describe-a(a)
      if a.at("corresponding",default:false){linebreak();[Corresponding author]}
      parbreak()
    }
    if g("short_title")!=""{[Short title: #g("short_title")];parbreak()}
    if g("word_count")!=""{[Word count: #g("word_count")];parbreak()}
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let private(with-conflicts:true)={
    section("Acknowledgments","acknowledgements")
    section("Funding","funding")
    if with-conflicts{section("Competing interests","conflicts")}
    section("Author contributions","author-contributions")
  }
  let public()={
    if named{
      section("Ethics statement","ethics")
      section("Data availability","data-availability")
    }else{
      section("Ethics statement","ethics-blind")
      section("Data availability","data-availability-blind")
    }
    section("AI use statement","ai-declaration")
  }
  let abstract()={
    if available("abstract"){section("Abstract","abstract")}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
  }
  let suppl()={
    first-title([Supplementary material])
    if named {for a in authors{block(a.name)}}
    first-title()
    if available("supplement") {s("supplement");parbreak()}
    if available("appendix"){section("Appendix","appendix")}
  }

  let image-alts(x)={
    if x.func()==image{
      let a=x.at("alt",default:"")
      if has(a){(a,)}else{()}
    }else{
      let children=x.at("children",default:())
      if x.has("body"){children.push(x.body)}
      children.map(image-alts).flatten()
    }
  }
  let display-record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    let lab=numbering(f.numbering,n)
    let desc=image-alts(p.body).dedup().join("; ")
    let alt=f.at("alt",default:none)
    if alt==none{alt=if has(desc){desc}else{if f.kind==table{"Table "}else{"Figure "}+str(lab)}}
    block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement #lab about here]))
    [#metadata((kind:f.kind,number:lab,alt:alt,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,supplement:f.supplement))<jams-display>]
  }
  let ordinary-table(t) = {
    [#metadata((kind:table,number:none,alt:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table]))<jams-display>]
  }
  let end-displays(k)=context{
    let rows=query(<jams-display>).map(x=>x.value).filter(x=>x.kind==k)
    for r in rows{
      pagebreak(weak:true)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      if r.number==none{
        r.body
      }else{
        set figure(supplement:r.supplement,numbering:_=>r.number,alt:r.alt)
        oni-figure(r.body,kind:r.kind,caption:r.title)
      }
      if r.translated!=none{block(above:4pt,r.translated)}
      if r.note!=none{block(above:4pt,r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let appendices()=if available("appendix"){
    pagebreak(weak:true)
    let material=s("appendix")
    let nodes=material.at("children",default:(material,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    let part(body,letter)={
      counter(heading).update((1,))
      set heading(numbering:(..ns)=>letter+"."+ns.pos().slice(1).map(str).join("."),supplement:[Appendix])
      for k in (table,image){counter(figure.where(kind:k)).update(0)}
      counter(math.equation).update(0)
      set figure(numbering:n=>letter+str(n))
      set math.equation(numbering:n=>"("+letter+str(n)+")")
      flow(body,levels:(3,))
    }
    if cuts.len()==0{
      heading(numbering:none)[Appendix A]
      part(material,"A")
    }else{
      for (i,start) in cuts.enumerate(){
        let old=nodes.at(start)
        let letter=numbering("A",i+1)
        let h=heading(numbering:none)[Appendix #letter: #old.body]
        let tag=old.at("label",default:none)
        if tag==none{h}else{[#h#tag]}
        let stop=cuts.at(i+1,default:nodes.len())
        let prefix=if i==0{nodes.slice(0,start)}else{()}
        part((prefix+nodes.slice(start+1,stop)).join(),letter)
      }
    }
  }
  if mode=="title"{
    first-title()
    if named{
      ident()
      private()
      section("Ethics statement","ethics")
      section("Data availability","data-availability")
      section("Anonymous declaration of competing interests","conflicts-blind")
    }
  }
  else if mode=="supplement"{suppl();if available("supplement") or available("appendix"){refs(lead:15.6pt,gap:15.6pt)}}
  else {
    first-title()
    if named{ident()}
    abstract()
    {
      show figure.where(kind:image):set figure(alt:"Figure supplied after the main text.")
      show figure.where(kind:table):set figure(alt:"Table supplied after the main text.")
      show figure.where(kind:image):display-record
      show figure.where(kind:table):display-record
      show table:t=>ordinary-table(t)
      flow(s("body"),levels:(3,))
      s("figures")
      s("tables")
      appendices()
    }
    public()
    if named{private(with-conflicts:false)}
    section("Declaration of competing interests","conflicts-blind")
    if named{section("Competing interests","conflicts")}
    refs(lead:15.6pt,gap:15.6pt)
    end-displays(table)
    end-displays(image)
    if mode=="review-copy"{section("Supplementary material","supplement")} else if mode == "manuscript" {
      if slots.at("supplement", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary material: Submit this separately.", "补充材料需另交。", "補充材料須另行提交。")))
    }
    }
  }
}
