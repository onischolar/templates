#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:.5in))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=6pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:.3in,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()<=4{numbering("1.1.",..n.pos())}else{none})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  set list(marker:[–])
  set enum(numbering:"(1)")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  set footnote.entry(gap:4pt,clearance:8pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt,stroke:.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:e=>context{if not query(<wtj-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here();let tc=counter("wtj-table-note");tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{let mark=numbering("1",tc.get().first());[#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<wtj-table-note>#super(mark)]}
      }
      body
    }
    context{
      let entries=query(<wtj-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in entries{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
      if entries.len()>0{counter(footnote).update(n=>n - entries.len())}
    }
  }
  let marked-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let xs=c.at("children",default:())
    if c.has("body"){xs.push(c.body)}
    xs.map(marked-alt).flatten()
  }
  show:oni-figures.with(layout:p=>{
    let title=if p.number==none{p.captions}else{block(width:100%,sticky:true,[#strong(p.number)#if p.kind==table{[:]}else{[.]} #p.title]);if p.translated!=none{block(p.translated)}}
    title
    if p.kind==table{table-body(p.body)}else{p.body}
    if p.note!=none{block(p.note)}
    p.footnotes
    if p.kind==image and mode=="figures"{
      let alts=marked-alt(p.body).filter(a=>has(a) and a!=number-text(p.title))
      block([*Alt text:* #if alts.len()>0{alts.join("; ")}else{[Please supply a meaningful description for the figure.]}])
    }
  })
  let sect(t,k)=if available(k){heading(numbering:none,outlined:false,t);s(k);parbreak()}
  let key(k)=if named and available(k){k}else{k+"-blind"}
  let title()=block(width:100%,sticky:true,align(left,strong(meta.title)))
  let info(a)={
    let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
    [#a.name#if a.at("corresponding",default:false){[ (corresponding author)]}. #(units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)).join(", ")]
  }
  let authornote()={
    for a in authors{block(info(a))}
    for k in ("contact-details","author-note","acknowledgements","funding"){if available(k){s(k);parbreak()}}
  }
  let authorline()=if named and authors.len()>0{
    block(width:100%,[#authors.map(a=>a.name).join(", ")#footnote(numbering:n=>"*",authornote())])
    counter(footnote).update(0)
  }
  let abstract()={
    if available("abstract"){heading(numbering:none,outlined:false)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    if has(g("jel_codes")){block([*JEL classification:* #g("jel_codes")])}
    if has(g("topic")){block([*Region / topic:* #g("topic")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let appendix()=if available("appendix"){
    let bits=s("appendix").at("children",default:(s("appendix"),))
    let top(x)=x.func()==heading and x.at("depth",default:1)==1
    let cuts=range(bits.len()).filter(i=>top(bits.at(i)))
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:bits.len())
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      {
        set heading(numbering:none,supplement:[Appendix]);set figure(numbering:n=>letter+str(n));set math.equation(numbering:n=>"("+letter+str(n)+")")
        if cuts.len()==0{heading[Appendix #letter]}else{
          let h=bits.at(cuts.at(i));let lab=h.at("label",default:none);let out=heading[Appendix #letter. #h.body]
          if lab!=none{[#out#lab]}else{out}
        }
        for (j,x) in bits.slice(start,stop).enumerate(){if cuts.len()==0 or start+j!=cuts.at(i){x}}
      }
    }
  }
  let refs()={
    let entries=s("bib_entries")
    if has(entries) or available("bib_manual"){
      heading(numbering:none,outlined:false)[Bibliography]
      if available("bib_manual"){s("bib_manual");parbreak()}
      if has(entries){oni-bib-default(mode:"hanging",entries:entries,hanging-indent:.4in,leading:lead,entry-spacing:lead)}
    }
  }
  let source()={s("body");s("figures");s("tables");appendix()}
  let only-art(input)=if has(input){
    for x in input.at("children",default:(input,)){
      let child=x.at("child",default:none)
      if x.func() in (figure,(context none).func()) or (child!=none and child.func()==(context none).func()){x}
    }
  }
  let supplementary()=if available("supplement") or available("supplementary-caption"){
    heading(numbering:none,outlined:false)[Supplementary material]
    set figure(numbering:"S1");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    s("supplement");sect("Supplementary captions","supplementary-caption")
  }
  let cover()=if named{
    title();sect("Cover letter","cover-letter")
    sect("Record of AI-assisted content creation","ai-documentation")
  }
  if mode=="title"{title();authorline();abstract();return}
  if mode=="bibliography"{title();refs();return}
  if mode=="cover"{cover();return}
  if mode=="supplement"{title();supplementary();return}
  if mode=="figures"{
    {
      show figure:f=>context{
        if f.kind==image{
          let p=oni-parts(f)
          let body=if p==none{f.body}else{p.body}
          let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
          let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
          let alts=marked-alt(body).filter(a=>has(a) and a!=number-text(title))
          pdf.artifact([#metadata((body:body,title:title,n:n,alt:alts,note:if p==none{none}else{p.note}))<wtj-art>])
        }
      }
      show table:none
      show footnote.entry:none
      show image:i=>pdf.artifact([#metadata((body:i,title:none,n:none,alt:marked-alt(i).filter(has),note:none))<wtj-art>])
      show text:none
      show raw:none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:none
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact({
      for k in ("body","figures"){only-art(s(k))}
      if available("appendix"){
        let bits=s("appendix").at("children",default:(s("appendix"),))
        let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,cuts.len())){
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{cuts.at(i)}
          counter(figure.where(kind:image)).update(0)
          {set figure(numbering:n=>letter+str(n));only-art(bits.slice(start,cuts.at(i+1,default:bits.len())).join())}
        }
      }
      })
    }
    context{
      for (i,r) in query(<wtj-art>).map(m=>m.value).enumerate(){
        if i>0{pagebreak(weak:true)}
        let alt=if r.alt.len()>0{r.alt.join("; ")}else if has(r.title){number-text(r.title)}else{"Figure"}
        {set figure(numbering:n=>r.n,alt:alt);set image(alt:alt);if r.n==none{r.body}else{oni-figure(r.body,kind:image,caption:r.title)}}
        if r.note!=none{block(r.note)}
      }
    }
    return
  }
  title();authorline();abstract()
  outline(title:[Table of contents],depth:4)
  source()
  sect("Additional captions","figure-legends");sect("Additional table notes","table-legends");sect("Additional notes","notes")
  for (t,k) in (("Competing interests","conflicts"),("Ethics statement","ethics"),("Consent","consent"),("Data availability","data-availability")){sect(t,key(k))}
  if named{sect("Author contributions","author-contributions")}
  sect("Declaration on the use of generative AI and AI-assisted technologies in the writing process",key("ai-declaration"))
  if available("bib_manual") or has(s("bib_entries")){pagebreak(weak:true);refs()}
  if available("supplement") or available("supplementary-caption"){
    if mode=="complete"{pagebreak(weak:true);supplementary()}else{block([Additional supplementary material is supplied separately.])}
  }
  if named and ("cover-letter","ai-documentation").any(available){
    if mode=="complete"{pagebreak(weak:true);cover()}else{block([The cover letter and AI process record accompany the submission separately.])}
  }
}
