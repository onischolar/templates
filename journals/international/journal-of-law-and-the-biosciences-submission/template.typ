#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0.5in,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:15.6pt,below:8pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set par(leading:14.3pt,spacing:14.3pt)
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let keys()=if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.sorted(key:lower).join(", ")])}
  let ident()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,x) in (("Present address",a.at("present_address",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(x){block([#lab: #x])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Author note","author-note");sect("Contact details","contact-details");sect("Present address details","present-address")
    sect("Author biographies","biography");sect("Author biographies","author-biography")
  }
  let titlepage()={title();block(g("article_type",d:"Original Article"));ident();if has(g("word_count")){block([Word count: #g("word_count")])};keys()}
  let abstract()={sect("Abstract","abstract");if not named{keys()}}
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
  let image-preview(p)={
    p.body
    p.words
    p.captions
    alt-lines(graphic-alt(p.body),p.title)
    if p.note!=none{block(p.note)}
    p.footnotes
  }
  let capture(body,source-only:false)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure:f=>context{
      if f.kind==image{
        let p=oni-parts(f)
        let art=if p==none{f.body}else{p.body}
        let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        let d=(n:n,body:art,title:cap,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:graphic-alt(art))
        pdf.artifact([#metadata(d)<jlb-art>])
        if not source-only{
          block(width:100%,above:8pt,below:8pt,[
            #strong([#f.supplement#if n!=none{[ #n]}])#if cap!=none{[: #cap]}
            #alt-lines(d.alt,cap)
            #if d.translated!=none{block(d.translated)}
            #if d.note!=none{block(d.note)}
            #if d.footnotes!=none{d.footnotes}
            #block(text(style:"italic",[The figure is supplied separately.]))
          ])
        }
      }else if not source-only{f}
    }
    if source-only{
      show selector(text).or(raw,line,heading,ref,math.equation,list,enum,parbreak,pagebreak):none
      show quote:q=>q.body
      show table:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jlb-source-footnote>])}
      pdf.artifact(body)
    }else{body}
  }
  let separate-figures()=context{
    for (i,r) in query(<jlb-art>).map(x=>x.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      block(width:100%,sticky:true,strong([#r.supplement#if r.n!=none{[ #r.n]}]))
      align(center,r.body)
      if r.title!=none{block(width:100%,r.title)}
      alt-lines(r.alt,r.title)
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let appendix()=if available("appendix"){
    let b=s("appendix")
    let bits=b.at("children",default:(b,))
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    for i in range(calc.max(cuts.len(),1)){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:bits.len())
      for c in (heading,figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        if cuts.len()==0{heading([])}
        bits.slice(start,stop).join()
      }
    }
  }
  let additional()={
    appendix()
    if available("supplement"){heading(numbering:none)[Supplementary material];counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);set figure(numbering:"S1");s("supplement")}
    sect("Supplementary captions","supplementary-caption")
  }
  let declarations()={
    if named{sect("Acknowledgements","acknowledgements");sect("Funding","funding");sect("Author contributions","author-contributions");sect("Permissions","permissions")}
    for (lab,k,b) in (("Conflict of interest","conflicts","conflicts-blind"),("Ethics statement","ethics","ethics-blind"),("Consent","consent-participate","consent-blind"),("Data availability","data-availability","data-availability-blind"),("AI use disclosure","ai-declaration","ai-declaration-blind")){sect(lab,if named{k}else{b})}
  }
  let main()={s("body");s("tables");s("figures")}
  let manual()=if available("bib_manual"){sect("Additional references","bib_manual")}
  if mode=="title"{titlepage()}
  else if mode=="figures"{
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<jlb-source-footnote>).any(m=>m.value==e.note.location()){e}}
    capture(main(),source-only:true)
    separate-figures()
    sect("Figure legends","figure-legends")
  }
  else if mode=="supplement"{title();additional();manual()}
  else if mode=="cover"{title();if named{ident();sect("Cover letter","cover-letter")}}
  else{
    if named{titlepage();if available("body") or available("abstract"){pagebreak(weak:true)}}else{title();block(g("article_type",d:"Original Article"));if has(g("word_count")){block([Word count: #g("word_count")])}}
    if named{title()}
    abstract()
    if mode=="complete"{show:oni-figures.with(layout:p=>if p.kind==image{image-preview(p)}else{oni-figure-layout(p)});main()}else{capture(main())}
    sect("Figure legends","figure-legends")
    declarations()
    manual()
    if mode=="complete"{additional();if named{sect("Cover letter","cover-letter")}}
    else{
      if available("appendix") or available("supplement") or available("supplementary-caption"){block([Supplementary material is supplied separately.])}
      if named and available("cover-letter"){block([The cover letter accompanies the submission.])}
    }
  }
}
