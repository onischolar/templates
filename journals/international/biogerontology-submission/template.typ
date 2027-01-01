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
  let eja=meta.at("target_journal",default:"bio")=="eja"
  let bsf=meta.at("target_journal",default:"bio")=="bsf"
  let serra=meta.at("target_journal",default:"bio")=="serra"
  let jnt=meta.at("target_journal",default:"bio")=="jnt"
  let awmh=meta.at("target_journal",default:"bio")=="awmh"
  let cnd=meta.at("target_journal",default:"bio")=="cnd"
  let mbd=meta.at("target_journal",default:"bio")=="mbd"
  let ntr=meta.at("target_journal",default:"bio")=="ntr"
  let bmdv=meta.at("target_journal",default:"bio")=="bmdv"
  let rect=meta.at("target_journal",default:"bio")=="rect"
  let resb=meta.at("target_journal",default:"bio")=="resb"
  let car=meta.at("target_journal",default:"bio")=="car"
  let veg=meta.at("target_journal",default:"bio")=="veg"
  let geo=meta.at("target_journal",default:"bio")=="geo"
  let ijhs=meta.at("target_journal",default:"bio")=="ijhs"
  let vr=meta.at("target_journal",default:"bio")=="vr"
  let venue=if ijhs{"Indian Journal of History of Science"}else if vr{"Virtual Reality"}else if eja{"European Journal of Ageing"}else if bsf{"Brain Structure and Function"}else if serra{"Stochastic Environmental Research and Risk Assessment"}else if jnt{"Journal of Neural Transmission"}else if awmh{"Archives of Women’s Mental Health"}else if cnd{"Cognitive Neurodynamics"}else if mbd{"Metabolic Brain Disease"}else if ntr{"Neurotoxicity Research"}else if bmdv{"Biomedical Microdevices"}else if rect{"Reviews of Environmental Contamination and Toxicology"}else if resb{"Reviews in Environmental Science and Bio/Technology"}else if geo{"Journal of Geovisualization and Spatial Analysis"}else if veg{"Vegetation History and Archaeobotany"}else if car{"Carbonates and Evaporites"}else{"Biogerontology"}
  let lead=3.8pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:if vr{(..n)=>if n.pos().len()<=3{numbering("1.1.1",..n.pos())}else{none}}else if serra{"1.1"}else{none})
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:10pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:lead,spacing:lead)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("sciento-table-note").update(0)
    {
      show footnote:f=>{
        counter("sciento-table-note").step()
        context{let mark=numbering("a",counter("sciento-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<sciento-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<sciento-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<sciento-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){if resb and mode in ("main","complete","title"){let typ=meta.at("article_type",default:"resb-review");let label=if typ=="resb-mini"{"Mini-Review Paper"}else if typ=="resb-perspective" or typ=="perspective"{"Perspective"}else{"Review Paper"};block(width:100%,below:4pt,text(style:"italic",label))};block(width:100%,below:9pt,text(size:10pt,weight:"bold",meta.title))}
  let identity()=if named{
    let corresponding=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a in corresponding or (corresponding.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let declarations(title-only:false)={
    let pairs=(("Funding","funding"),("Competing interests","conflicts"),("Author contributions","author-contributions"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("AI use declaration","ai-declaration"))
    if true{
      heading(numbering:none)[Statements and Declarations]
      for (label,k) in pairs{
        let geo-private=k in ("funding","conflicts","author-contributions","ethics","consent")
        if not ((mode!="title" or cnd) and k=="ai-declaration") and (not geo or (if title-only{geo-private}else{not named or not geo-private})){
          let key=if named{k}else{k+"-blind"}
          if ((k=="conflicts" and (not geo or title-only or present(key))) or (k=="funding" and not ijhs and not jnt and not awmh and not cnd and (not geo or title-only or present(key)))) or (k=="data-availability" and not ijhs and not rect and not resb and not veg and meta.at("article_type",default:"research") in ("research","methodology","awmh-research","awmh-short","cnd-research","cnd-brief","mbd-research","mbd-short")){heading(numbering:none,label);s(key);parbreak()}
          else{section(label,key)}
        }
      }
    }
  }
  let abstract()={
    if ijhs{
      let pairs=(("Purpose","abstract-objective"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusion","abstract-conclusions"))
      if present("abstract") or pairs.any(((_,k))=>present(k)){heading(numbering:none)[Abstract];if present("abstract"){s("abstract");parbreak()};for (label,k) in pairs{if present(k){block([#strong(label): #s(k)])}}}
    }else if jnt or awmh{
      let typ=meta.at("article_type",default:"research")
      let pairs=(("Purpose","abstract-objective"),("Methods","abstract-methods"),("Results","abstract-results"),(if awmh{"Conclusions"}else{"Conclusion"},"abstract-conclusions"))
      if present("abstract") or pairs.any(((_,k))=>present(k)){
        heading(numbering:none)[Abstract];s("abstract")
        if typ=="research" or (awmh and typ in ("review","awmh-research","awmh-review","awmh-short")){for (label,k) in pairs{block([#strong(label): #s(k)])}}else{for (_,k) in pairs{if present(k){s(k);parbreak()}}}
      }
    }else if cnd or mbd or ntr or bmdv or rect or resb or geo or veg or car or vr{
      let parts=("abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
      if present("abstract") or parts.any(present){heading(numbering:none)[Abstract];s("abstract");parbreak();for k in parts{if present(k){s(k);parbreak()}}}
    }else{section("Abstract","abstract")}
    if has(meta.at("trial_registration",default:"")){block([Trial registration: #meta.trial_registration])}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(if awmh{"; "}else{" · "})])}
  }
  let title-note()=if bsf or serra or awmh or cnd or mbd or ntr or bmdv or rect or resb or geo or veg or car or vr{if present("source-note"){footnote(numbering:n=>"")[#s("source-note")]}}else{section("Title note","source-note")}
  let wordcount()=if eja and (present("body") or present("abstract") or has(meta.at("word_count",default:""))){block([Word count: #meta.at("word_count",default:"")])}
  let ga()={set figure(numbering:none);s("graphical-abstract")}
  if mode=="graphical"{set page(numbering:none);ga();return}
  if mode=="cover"{title();if named{identity();section("Cover letter","cover-letter")};return}
  if mode=="title"{title();identity();wordcount();if named{title-note();if not ijhs{section("Acknowledgements","acknowledgements")};section("Author note","author-note");if cnd{declarations()}else if geo{declarations(title-only:true)}};abstract();return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");references();return}
  let separate=not jnt and not ijhs and named and (people.len()>0 or ("source-note","acknowledgements","funding","author-note","contact-details","conflicts","author-contributions","ethics","consent","data-availability").any(present))
  if separate{
    title();identity();wordcount();title-note();section("Acknowledgements","acknowledgements");section("Author note","author-note");if cnd{declarations()}else if geo{declarations(title-only:true)};pagebreak(weak:true)
  }
  title()
  if not separate{
    identity();wordcount()
    if bsf or serra or awmh or cnd or mbd or ntr or bmdv or rect or resb or geo or veg or car or vr{let key=if named{"source-note"}else{"source-note-blind"};if present(key){footnote(numbering:n=>"")[#s(key)]}}else{section("Title note",if named{"source-note"}else{"source-note-blind"})}
    if named{if not ijhs{section("Acknowledgements","acknowledgements")};section("Author note","author-note")}
  }
  abstract()
  if present("graphical-abstract"){
    if mode=="complete"{heading(numbering:none)[Graphical abstract];{ga()};counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)}
    else{block([The graphical abstract is supplied separately.])}
  }
  section("List of symbols","symbols")
  if bsf or serra or awmh or cnd or mbd or ntr or bmdv or rect or resb or geo or veg or car or vr{counter(footnote).update(0)}
  oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ai()=if ijhs or serra or jnt or awmh or cnd or mbd or ntr or bmdv or rect or resb or geo or veg or car or vr{let k=if named{"ai-declaration"}else{"ai-declaration-blind"};if present(k){heading(level:2,numbering:none)[AI use declaration];s(k);parbreak()}}else{section("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})}
    for (i,x) in items.enumerate(){
      if stop!=none and i==stop{ai()}
      x
    }
    if stop==none{ai()}
  },levels:(4,5))
  s("figures");s("tables")
  if present("appendix"){
    if bsf or serra or vr{
      let pieces=s("appendix").at("children",default:(s("appendix"),))
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,starts.len())){
        let letter=numbering("A",i+1)
        counter(heading).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1): h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          set math.equation(numbering:n=>[(#letter#n)])
          if starts.len()==0{heading(level:1,[Appendix])}
          oni-run-in-headings(pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join(),levels:(4,5))
        }
      }
    }else{{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]));oni-run-in-headings(s("appendix"),levels:(4,5))}}
  }
  section("Additional notes","notes")
  if bsf or serra or mbd{references()}
  if (not cnd or not separate or not named) and (present("body") or present("abstract") or ((ijhs or jnt or awmh or cnd or mbd or ntr or bmdv or rect or resb or geo or veg or car or vr) and ("abstract-objective","abstract-methods","abstract-results","abstract-conclusions").any(present)) or ("funding","conflicts","data-availability","materials-availability","code-availability","author-contributions","ethics","consent").any(k=>present(if named{k}else{k+"-blind"}))){declarations()}
  if ijhs{if named{section("Acknowledgements","acknowledgements")};block([The view(s) expressed in the articles are of the author(s) and INSA does not necessarily own responsibility for the same.])}
  if not (bsf or serra or mbd){references()}
  section("Additional figure legends","figure-legends")
  section("Table legends","table-legends")
  section("Supplementary material captions","supplementary-caption")
  if named and present("cover-letter"){if mode=="complete"{section("Cover letter","cover-letter")}else{block[The cover letter accompanies the submission separately.]}}
  if present("supplement"){if mode=="complete"{if ijhs or veg or car or vr{
    pagebreak(weak:true);title();block(venue);identity();heading(numbering:none)[Supplementary material]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement")
  }else{section("Supplementary material","supplement")}}else{block([Supplementary material is supplied separately.])}}
}
