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
  let lead=2pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.3in,all:false),justify:false)
  set heading(numbering:(..n)=>if n.pos().len()<=3{numbering("1.1",..n.pos())}else{none})
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set text(style:"normal")
  show heading.where(level:2):set text(style:"normal")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  set list(marker:[–])
  set enum(numbering:"1.")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(gap:4pt,clearance:8pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt,stroke:.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:e=>context{if not query(<clp-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here();let tc=counter("clp-table-note");tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{let mark=numbering("a",tc.get().first());[#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<clp-table-note>#super(mark)]}
      }
      body
    }
    context{
      let entries=query(<clp-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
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
    let captions={p.words;if p.number==none{p.captions}else{
      block(width:100%,sticky:p.above,[#strong(p.number) #p.title])
      if p.translated!=none{block(p.translated)}
    }}
    if p.above{captions;v(4pt,weak:true)}
    if p.kind==table{table-body(p.body)}else{p.body}
    if not p.above{v(4pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let sect(t,k)=if available(k){heading(numbering:none,outlined:false,t);s(k);parbreak()}
  let key(k)=if named{k}else{k+"-blind"}
  let title()=block(width:100%,sticky:true,text(size:12pt,weight:"bold",meta.title))
  let info(a)={
    let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
    let explicit=authors.filter(x=>x.at("corresponding",default:false))
    let fallback=authors.find(x=>has(x.at("email",default:"")))
    [#a.name#if a in explicit or (explicit.len()==0 and a==fallback){[ (corresponding author)]}. #(units+("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has)).join(", ")]
  }
  let identity(details:true)=if named{for a in authors{block(width:100%,info(a))};if details{sect("Author note","author-note");sect("Contact details","contact-details")}}
  let declarations(title-file:false)={
    let keys=(("Funding","funding"),("Competing interests","competing-interests"),("Ethical approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Author contributions","author-contributions"))
    let selected=if title-file and not named{()}else{keys.filter(x=>available(key(x.at(1))))}
    let data=false
    let coi=title-file and named and not available("competing-interests")
    if selected.len()>0 or data or coi{heading(numbering:none,outlined:false)[Declarations];for (label,k) in keys{
      if available(key(k)) and not (title-file and not named){sect(label,key(k))}
      else if k=="competing-interests" and coi{heading(level:2,numbering:none,outlined:false)[Competing interests]}
    }}
  }
  let title-page()={
    title();identity()
    if named{sect("Acknowledgements","acknowledgements");sect("Title note","source-note");declarations(title-file:true)}
  }
  let abstract()={
    let ks=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if ks.any(available){heading(numbering:none,outlined:false)[Abstract];for k in ks{if available(k){s(k);parbreak()}}}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let appendix()=if available("appendix"){
    let bits=s("appendix").at("children",default:(s("appendix"),))
    let top(x)=x.func()==heading and x.at("depth",default:1)==1
    let cuts=range(bits.len()).filter(i=>top(bits.at(i)))
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:bits.len())
      counter(math.equation).update(0)
      {
        set heading(numbering:none,supplement:[Appendix]);set math.equation(numbering:n=>"("+letter+str(n)+")")
        if cuts.len()==0{heading[Appendix #letter]}else{
          let h=bits.at(cuts.at(i));let lab=h.at("label",default:none);let out=heading[Appendix #letter. #h.body]
          if lab!=none{[#out#lab]}else{out}
        }
        for (j,x) in bits.slice(start,stop).enumerate(){if cuts.len()==0 or start+j!=cuts.at(i){x}}
      }
    }
  }
  let refs(force:false)={
    let entries=s("bib_entries")
    let full=force or mode=="complete" or g("reference_list",d:"bibliography")=="bibliography"
    if available("bib_manual") or (full and has(entries)){
      heading(numbering:none,outlined:false)[Bibliography]
      if available("bib_manual"){s("bib_manual");parbreak()}
      if full and has(entries){oni-bib-default(mode:"hanging",entries:entries,hanging-indent:.3in,leading:lead,entry-spacing:lead)}
    }
    if not full and has(entries){for e in entries{if e.target!=none{[#metadata(none)#label(e.target)]}}}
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
    s("supplement");if mode!="complete"{sect("Supplementary captions","supplementary-caption")}
  }
  let cover()={title();if named{sect("Cover letter","cover-letter")}}
  if mode=="title"{title-page();return}
  if mode=="cover"{cover();return}
  if mode=="supplement"{title();block([Criminal Law and Philosophy]);identity(details:false);supplementary();refs(force:true);return}
  if mode=="figures"{
    {
      show figure:f=>context{
        if f.kind==image{
          let p=oni-parts(f)
          let body=if p==none{f.body}else{p.body}
          let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
          let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
          let alts=marked-alt(body).filter(a=>has(a) and a!=number-text(title))
          pdf.artifact([#metadata((body:body,title:title,n:n,alt:alts,note:if p==none{none}else{p.note}))<clp-art>])
        }
      }
      show table:none
      show footnote.entry:none
      show image:i=>pdf.artifact([#metadata((body:i,title:none,n:none,alt:marked-alt(i).filter(has),note:none))<clp-art>])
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
          only-art(bits.slice(start,cuts.at(i+1,default:bits.len())).join())
        }
      }
      })
    }
    context{
      for (i,r) in query(<clp-art>).map(m=>m.value).enumerate(){
        if i>0{pagebreak(weak:true)}
        let alt=if r.alt.len()>0{r.alt.join("; ")}else if has(r.title){number-text(r.title)}else{"Figure"}
        {set figure(numbering:n=>r.n,alt:alt);set image(alt:alt);if r.n==none{r.body}else{oni-figure(r.body,kind:image,caption:r.title)}}
        if r.note!=none{block(r.note)}
      }
    }
    return
  }
  if named{
    title-page()
    if available("body"){pagebreak(weak:true);title()}
  }else{title();sect("Title note","source-note-blind")}
  abstract()
  let b=s("body");let items=if has(b){b.at("children",default:(b,))}else{()}
  let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[Methodology],[Materials and Methods]))
  let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
  let ai()=sect("AI use declaration",key("ai-declaration"))
  for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};x}
  if stop==none{ai()}
  s("figures");s("tables");appendix()
  sect("Figure captions","figure-legends");sect("Table captions","table-legends");sect("Notes","notes")
  if not named{declarations()}
  refs()
  sect("Supplementary captions","supplementary-caption")
  if available("supplement"){
    if mode=="complete"{pagebreak(weak:true);title();block([Criminal Law and Philosophy]);identity(details:false);supplementary()}else{block([Supplementary material accompanies the submission separately.])}
  }
  if named and available("cover-letter"){
    if mode=="complete"{pagebreak(weak:true);cover()}else{block([The cover letter accompanies the submission separately.])}
  }
}
