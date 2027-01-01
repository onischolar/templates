#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let venue=meta.at("journal",default:"Cliometrica")
  let itt=venue=="Information Technology & Tourism"
  let population=venue=="Journal of Population Economics"
  let omr=venue=="Operations Management Research"
  let econ=venue=="Journal of Economics"
  let ail=venue=="Artificial Intelligence and Law"
  let mrq=venue=="Management Review Quarterly"
  let rms=venue=="Review of Managerial Science"
  let mtdm=venue=="Mechanics of Time-Dependent Materials"
  let ijmmd=venue=="International Journal of Mechanics and Materials in Design"
  let dmkd=venue=="Data Mining and Knowledge Discovery"
  let adac=venue=="Advances in Data Analysis and Classification"
  let ksu=venue=="Journal of King Saud University Computer and Information Sciences"
  let cam=venue=="Computational and Applied Mathematics"
  let topoi=venue=="Topoi"
  let sma=venue=="Statistical Methods & Applications"
  let mmor=venue=="Mathematical Methods of Operations Research"
  let msc=meta.at("msc_codes",default:"")
  let jel=meta.at("jel_codes",default:"")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:3.8pt,spacing:6pt,justify:false)
  set heading(numbering:(..nums)=>if nums.pos().len()<=3{numbering("1.1",..nums.pos())}else{""})
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:4pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:10pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("phil-table-note").update(0)
    {
      show footnote:f=>{
        counter("phil-table-note").step()
        context{let mark=numbering("a",counter("phil-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<phil-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<phil-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if (itt or population or omr or econ or ail or mrq or rms or ksu or dmkd or adac or cam or topoi or sma or mmor) and ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<phil-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:9pt,text(size:14pt,weight:"bold",meta.title))}
  let identity()=if named{
    let chosen=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a.at("corresponding",default:false) or ((mtdm or ijmmd or ksu or dmkd or adac or cam or topoi or sma or mmor) and chosen.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let title-note(key)=if adac or cam or topoi or sma or mmor{
    if present(key){footnote(numbering:n=>"")[#s(key)]}
  }else{section("Title note",key)}
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:3.8pt,entry-spacing:6pt)}else{s("bib_manual")}
  }
  let rms-declarations()={
    heading(numbering:none)[Declarations]
    for (label,k) in (("Funding","funding"),("Competing interests","conflicts"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Authors’ contributions","author-contributions")){
      let key=if named{k}else{k+"-blind"}
      if k in ("conflicts","data-availability") or present(key){heading(numbering:none,label);s(key);parbreak()}
    }
  }
  let new-pairs=(("Funding","funding"),("Competing interests","conflicts"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Author contributions","author-contributions"))
  let sma-declarations()={
    heading(numbering:none)[Declarations]
    for (label,k) in new-pairs{
      let key=if named{k}else{k+"-blind"}
      if k in ("funding","conflicts","data-availability") or present(key){heading(level:2,numbering:none,label);s(key);parbreak()}
    }
  }
  let mmor-declarations()={
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in new-pairs{
      if k not in ("conflicts","author-contributions"){
        let key=if named{k}else{k+"-blind"}
        if k in ("funding","data-availability") or present(key){heading(level:2,numbering:none,label);s(key);parbreak()}
      }
    }
  }
  let portal()={
    section("Author contributions",if named{"author-contributions"}else{"author-contributions-blind"})
    section("Competing interests",if named{"conflicts"}else{"conflicts-blind"})
  }
  let new-title()={
    title();identity();title-note(if named{"source-note"}else{"source-note-blind"})
    if named{section("Acknowledgements","acknowledgements");section("Author note","author-note")}
  }
  let declarations()={
    if rms or mtdm or ijmmd{rms-declarations();return}

    let pairs=(("Competing interests","conflicts"),("Author contributions","author-contributions"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("AI use declaration","ai-declaration"))
    if true{
      heading(numbering:none,if topoi and named{[Declarations]}else{[Statements and Declarations]})
      for (label,k) in pairs{
        if not ((mode!="title" or adac) and k=="ai-declaration"){
          let key=if named{k}else{k+"-blind"}
          if k=="conflicts" and (named or cam) or k=="data-availability" and not omr and not adac and not cam{heading(numbering:none,label);s(key);parbreak()}
          else{section(label,key)}
        }
      }
    }
  }
  if mode=="declarations"{
    title();identity()
    if sma{sma-declarations()}else if mmor{heading(numbering:none)[Submission declaration information];portal()}
    else{heading(numbering:none)[Declaration information];for (label,k) in new-pairs{section(label,if named{k}else{k+"-blind"})}}
    return
  }
  if mode=="title" and sma{new-title();sma-declarations();return}
  if mode=="title" and mmor{new-title();section("Abstract","abstract");if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(" · ")])};if has(msc){block([*MSC Classification* #msc])};if has(jel){block([*JEL Classification* #jel])};return}
  if mode=="title"{title();identity();section("Conference paper extension",if named{"conference-extension"}else{"conference-extension-blind"});if named{title-note("source-note");section("Acknowledgements","acknowledgements");if not rms and not mtdm and not ijmmd and not ksu and not dmkd and not sma and not mmor{section("Funding","funding")};section("Author note","author-note")};section("Abstract","abstract");if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])};if has(msc) or ksu or adac{block(width:100%,[*MSC Classification* #msc])};if has(jel) or population or econ or mrq or rms or ksu{block(width:100%,[*JEL Classification* #jel])};if ksu or dmkd{if named{section("Funding","funding");section("Competing interests","conflicts");section("Author contributions","author-contributions")}}else if not mtdm{declarations()};return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");references();return}
  let separate=(sma and named and has(meta.title)) or ((itt or omr or ail or mrq or rms or ijmmd or ksu or adac or topoi or sma) and named and (people.len()>0 or ("source-note","acknowledgements","funding","author-note","contact-details","conflicts","author-contributions","ethics","consent","data-availability").any(present)))
  if separate and sma{new-title();sma-declarations();pagebreak(weak:true)}
  else if separate{
    title();identity();title-note("source-note");section("Acknowledgements","acknowledgements");if not rms and not mtdm and not ijmmd and not ksu and not dmkd and not sma and not mmor{section("Funding","funding")};section("Author note","author-note");if mrq{section("Competing interests","conflicts")}else if not ksu{declarations()};pagebreak(weak:true)
  }
  title()
  if not separate{
    identity()
    title-note(if named{"source-note"}else{"source-note-blind"})
    if named{section("Acknowledgements","acknowledgements");if not rms and not mtdm and not ijmmd and not ksu and not dmkd and not sma and not mmor{section("Funding","funding")};section("Author note","author-note")}
  }
  section("Conference paper extension",if named{"conference-extension"}else{"conference-extension-blind"})
  section("Abstract","abstract")
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  if has(msc) or ksu or adac{block(width:100%,[*MSC Classification* #msc])};if has(jel) or population or econ or mrq or rms or ksu{block(width:100%,[*JEL Classification* #jel])}
  if adac or cam or topoi or sma or mmor{counter(footnote).update(0)}
  {
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    for (i,x) in items.enumerate(){
      if stop!=none and i==stop{section("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})}
      x
    }
    if stop==none{section("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})}
  }
  s("figures");s("tables")
  if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  if not named and not mrq and not rms and not mtdm and not ijmmd and not ksu and not dmkd and not sma and not mmor{section("Funding","funding-blind")}
  if mmor{mmor-declarations()}else if not separate and not mrq and not ksu and not dmkd and not sma{declarations()}
  section("Additional notes","notes")
  references()
  if mmor and (present(if named{"author-contributions"}else{"author-contributions-blind"}) or present(if named{"conflicts"}else{"conflicts-blind"})){
    if mode=="complete"{heading(numbering:none)[Submission declaration information];portal()}else{block([Author contributions and competing interests are supplied through the submission system.])}
  }
  if sma and not named and mode=="complete" and new-pairs.any(((_,k))=>present(k+"-blind")){pagebreak(weak:true);title();sma-declarations()}
  if (mrq or ksu or dmkd) and (present("body") or present("abstract") or ("funding","conflicts","author-contributions","ethics","consent","data-availability","funding-blind","conflicts-blind","data-availability-blind").any(present)){
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Funding","funding"),("Competing Interests","conflicts"),("Author Contributions","author-contributions"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability")){
      let key=if named{k}else{k+"-blind"}
      if k in ("funding","conflicts","data-availability") or present(key){
        heading(level:2,numbering:none,label);s(key);parbreak()
      }
    }
  }
  section("Additional figure legends","figure-legends")
  section("Table legends","table-legends")
  if present("supplementary-caption") and (not (mtdm or ijmmd or ksu or dmkd or adac or cam or sma or mmor) or mode!="complete"){section("Supplementary material captions","supplementary-caption")}
  if present("supplement"){if mode=="complete"{
    if mtdm or ijmmd or ksu or dmkd or adac or cam or sma or mmor{
      if adac or cam or sma or mmor{pagebreak(weak:true);title();block(venue);identity()}
      heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);s("supplement");section("Supplementary material captions","supplementary-caption")}
    else{section("Supplementary material","supplement")}
  }else{block([Supplementary material is supplied separately.])}}
  else if (mtdm or ijmmd or ksu or dmkd or adac or cam or sma or mmor) and mode=="complete"{section("Supplementary material captions","supplementary-caption")}
}
