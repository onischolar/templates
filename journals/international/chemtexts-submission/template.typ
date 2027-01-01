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
  let venue="ChemTexts"
  let typ=meta.at("article_type",default:"lecture")
  let level=meta.at("educational_level",default:"")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:3.8pt,spacing:6pt,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()<=3{numbering("1.1.1",..n.pos())}else{none})
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:2):set text(weight:"regular")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>emph([#h.body. ])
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
    counter("chemtexts-table-note").update(0)
    {
      show footnote:f=>{
        counter("chemtexts-table-note").step()
        counter(footnote).update(n=>n - 1)
        context{let mark=numbering("a",counter("chemtexts-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<chemtexts-table-note>]}
      }
      body
    }
    context{for m in query(selector(<chemtexts-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
  }
  show footnote.entry:e=>context{if not query(<chemtexts-table-note>).any(m=>m.value.loc==e.note.location()){e}}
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
    let cs=people.filter(a=>a.at("corresponding",default:false))
    if cs.len()==0{let c=people.find(a=>has(a.at("email",default:"")));if c!=none{cs=(c,)}}
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let affiliation=units+("department","location","address").map(k=>a.at(k,default:"")).filter(has)
      let details=("email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a in cs{details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if affiliation.len()>0{[: #affiliation.join("; ")]}#if details.len()>0{[; #details.join("; ")]}])
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      if has(a.at("note",default:"")){block(a.note)}
    }
    section("Contact details","contact-details")
  }
  let educational-level()=block([*Educational level:* #level])
  let abstract()={
    section("Abstract","abstract");educational-level()
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:3.8pt,entry-spacing:6pt)}else{s("bib_manual")}
  }
  let key(k)=if named and present(k){k}else{k+"-blind"}
  let declarations()={
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Funding","funding"),("Competing interests","conflicts"),("Author contributions","author-contributions"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Ethics approval","ethics"),("Consent","consent")){
      if k=="conflicts" or (k=="data-availability" and meta.at("contains_original_research",default:false)){heading(level:2,numbering:none,label);s(key(k));parbreak()}else{section(label,key(k))}
    }
    section("AI declaration",key("ai-declaration"))
  }
  let methods()={
    let b=s("body")
    let parts=if has(b){b.at("children",default:(b,))}else{()}
    let start=parts.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[Materials and methods],[Materials and Methods]))
    let stop=if start==none{none}else{range(start+1,parts.len()).find(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)}
    if stop==none{oni-run-in-headings(b,levels:(4,5));section("Use of artificial intelligence in research",key("ai-research"))}
    else{oni-run-in-headings(parts.slice(0,stop).join(),levels:(4,5));section("Use of artificial intelligence in research",key("ai-research"));oni-run-in-headings(parts.slice(stop).join(),levels:(4,5))}
  }
  let supplement(with-title:false)={
    if with-title{title();block(venue);identity()}
    heading(numbering:none)[Supplementary Information]
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    s("supplement");section("Supplementary material captions","supplementary-caption");section("Native-language translation","native-language-translation")
  }
  let graphics()=if present("graphical-abstract"){heading(numbering:none)[Graphical abstract];s("graphical-abstract")}
  let cover()={title();identity();if named{section("Author note","author-note");section("Acknowledgments","acknowledgements")}}
  if mode=="title"{cover();abstract();return}
  if mode=="supplement"{supplement(with-title:true);return}
  if mode=="graphical"{title();graphics();return}
  cover();abstract();methods();s("figures");s("tables")
  if present("appendix"){
    counter(heading).update(0)
    {
      set heading(supplement:[Appendix],numbering:"A.1")
      show heading.where(level:1):h=>context block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])
      oni-run-in-headings(s("appendix"),levels:(4,5))
    }
  }
  declarations();section("Additional notes","notes");references()
  section("Additional figure legends","figure-legends");section("Table legends","table-legends")
  if named{section("Author biography","author-biography");s("author-photo")}
  if present("graphical-abstract"){if mode=="complete"{pagebreak(weak:true);graphics()}else{block([The graphical abstract is submitted separately.])}}
  if present("supplement") or present("supplementary-caption") or present("native-language-translation"){
    if mode=="complete"{pagebreak(weak:true);supplement()}else{block([Supplementary information is submitted separately.]);section("Online Resource captions","supplementary-caption")}
  }
}
