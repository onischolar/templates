#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let bodyfont=("Calibri",)+latin-sans
  let headfont=("Cambria",)+latin-serif
  let lead=9.15pt
  let gap=15.15pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:25mm,bottom:20mm),numbering:"1",number-align:bottom+right)
  set text(font:bodyfont,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:gap,justify:false)
  set heading(numbering:none)
  show heading:set text(font:headfont,size:13pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:6pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt,style:"italic")
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:gap)
  set math.equation(numbering:"(1)")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:gap)
  set figure.caption(separator:[. ])
  show figure:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
  let title()=if has(meta.title){block(width:100%,below:6pt,sticky:true,align(center,text(font:headfont,size:14pt,weight:"bold",meta.title)))}
  let sect(t,k,level:1)=if available(k){heading(level:level,numbering:none,t);s(k);parbreak()}
  let keys()=if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  let ident()=if named{
    let units=authors.map(a=>a.affiliation_list.map(u=>u.at("name",default:""))).flatten().filter(has).dedup()
    let equal=authors.filter(a=>a.at("equal_contribution",default:false))
    align(center,{
      for (i,a) in authors.enumerate(){
        if i>0{[, ]}
        a.name
        let labels=a.affiliation_list.map(u=>units.position(x=>x==u.at("name",default:""))).filter(x=>x!=none).map(x=>numbering("a",x+1)).dedup()
        if labels.len()>0{super(labels.join(","))}
        if a.at("corresponding",default:false){super("*")}
        if a.at("equal_contribution",default:false){super([†])}
      }
      if equal.len()>0 or available("equal-contribution"){footnote(numbering:n=>[†],{if equal.len()>0{[ #equal.map(a=>a.name).join(", ") contributed equally. ]};if available("equal-contribution"){s("equal-contribution")}})}
    })
    for (i,u) in units.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
    for a in authors{
      if has(a.at("present_address",default:"")){block([#a.name — Present address: #a.present_address])}
      if has(a.at("orcid",default:"")){block([#a.name — ORCID: #a.orcid])}
    }
    sect("Present address details","present-address")
    if has(g("short_title")){block([Short Title: #g("short_title")])}
    for a in authors.filter(a=>a.at("corresponding",default:false)){
      block([*Corresponding Author:* #a.name])
      for (lab,x) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("E-mail address",a.at("email",default:""))){if has(x){block([#lab: #x])}}
    }
    sect("Contact details","contact-details");sect("Author note","author-note")
  }
  let abstract()={sect("Abstract","abstract");keys();sect("Lay summary","lay-summary")}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let alt-lines(values,title)={
    let title-text=number-text(title)
    let missing(x)=x==none or x=="" or x==title-text or x=="Figure"
    let valid=values.filter(x=>not missing(x)).dedup()
    if valid.len()>0{block(width:100%,above:3pt,below:3pt,[#strong[Alt text:] #valid.join("; ")])}
    if values.len()==0 or values.any(missing){block(width:100%,above:3pt,below:3pt,[#strong[Alt text:] Add a description of this image for accessibility.])}
  }
  let layout(p)=if p.kind==image{
    align(center,p.body)
    p.words
    p.captions
    alt-lines(graphic-alt(p.body),p.title)
    if p.note!=none{block(p.note)}
    p.footnotes
  }else{oni-figure-layout(p)}
  show:oni-figures.with(layout:layout)
  let capture-tables(body)={
    show figure:f=>context{
      if f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))}
        let item=(n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement)
        pdf.artifact([#metadata(item)<hde-table>])
        block(width:100%,above:6pt,below:6pt,[#f.supplement#if n!=none{[ #n]} appears at the end of the manuscript.])
      }else{f}
    }
    show table:t=>{
      pdf.artifact([#metadata((n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table]))<hde-table>])
      block(width:100%,above:6pt,below:6pt,[The table appears at the end of the manuscript.])
    }
    body
  }
  let replay()=context{
    let rows=query(<hde-table>).map(m=>m.value)
    if rows.len()>0{
      pagebreak(weak:true)
      for (i,r) in rows.enumerate(){
        if i>0{pagebreak(weak:true)}
        if r.n!=none{block(width:100%,sticky:true,strong([#r.supplement #r.n#if r.title!=none{[. #r.title]}]))}
        r.body
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
      }
    }
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:gap,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let declarations()={
    let ack=if named{s("acknowledgements")}else{none}
    let ai=if named{s("ai-declaration")}else{s("ai-declaration-blind")}
    if has(ack) or has(ai){heading(level:2,numbering:none)[Acknowledgements];if has(ack){ack};if has(ai){parbreak();block([*AI use disclosure:* #ai])}}
    let ethics=if named{("statement-of-ethics","ethics","consent-participate","consent-publication")}else{("ethics-blind","consent-blind","consent-publication-blind")}
    if ethics.any(available){heading(level:2,numbering:none)[Statement of Ethics];for k in ethics{if available(k){s(k);parbreak()}}}
    let coi=if named{("conflict-of-interest","conflicts")}else{("conflicts-blind",)}
    if coi.any(available) or g("conflict_status")=="none"{heading(level:2,numbering:none)[Conflict of Interest Statement];if coi.any(available){for k in coi{if available(k){s(k);parbreak()}}}else{[None declared.]}}
    if (named and available("funding")) or g("funding_status")=="none"{heading(level:2,numbering:none)[Funding Sources];if named and available("funding"){s("funding")}else{[None declared.]}}
    if named{sect("Author Contributions","author-contributions",level:2);sect("Permissions","permissions",level:2)}
    sect("Data Availability Statement",if named{"data-availability"}else{"data-availability-blind"},level:2)
  }
  let appendix()=if available("appendix"){
    let b=s("appendix")
    let pieces=b.at("children",default:(b,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let begin=if i==0{0}else{cuts.at(i)}
      let end=cuts.at(i+1,default:pieces.len())
      {
        for c in (heading,figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        if cuts.len()==0{heading([])}
        pieces.slice(begin,end).join()
      }
    }
  }
  let supplemental()={appendix();sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption")}
  let abstract-graph()=if available("graphical-abstract"){if mode=="complete"{s("graphical-abstract")}else{show figure:f=>f.body;align(center,s("graphical-abstract"))}}
  let cover()=if named{title();sect("Cover letter","cover-letter");if available("ai-declaration-cover"){sect("AI use disclosure","ai-declaration-cover")}else{sect("AI use disclosure","ai-declaration")}}
  let content()={abstract();s("body");s("figures");s("tables");declarations()}
  if mode=="title"{title();ident();keys()}
  else if mode=="cover"{cover()}
  else if mode=="graphical-abstract"{abstract-graph()}
  else if mode=="supplement"{title();supplemental();refs()}
  else{
    title()
    if named{ident();if available("body") or available("abstract"){pagebreak(weak:true)}}
    {
      set par.line(numbering:if g("line_numbers",d:true){n=>text(size:10pt,str(n))}else{none},number-clearance:14pt)
      capture-tables(content())
    }
    refs()
    sect("Figure Legends","figure-legends")
    replay()
    if mode=="complete"{supplemental();if available("graphical-abstract"){pagebreak(weak:true);heading(numbering:none)[Graphical abstract];abstract-graph()};if named and (available("cover-letter") or available("ai-declaration-cover")){pagebreak(weak:true);cover()}}
    else{
      if available("appendix") or available("supplement") or available("supplementary-caption"){block([Supplementary material is supplied separately.])}
      if available("graphical-abstract"){block([The graphical abstract is supplied separately.])}
      if named and (available("cover-letter") or available("ai-declaration-cover") or available("ai-declaration")){block([The cover letter and any AI disclosure accompany the submission.])}
    }
  }
}
