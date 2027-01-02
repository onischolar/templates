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
  let typ=meta.at("article_type",default:"research")
  let target=meta.at("target_journal",default:"earth")
  let agg=target=="agg"
  let ctw=target=="ctw"
  let portal-target=agg or ctw
  let jo=target=="jo"
  let geo=target=="geodesy"
  let beeg=target=="beeg"
  let ggger=target=="ggger"
  let bee=target=="bee"
  let anthro=target=="anthro"
  let red=target=="red"
  let wood=target=="wood"
  let journal=if agg{"Acta Geodaetica et Geophysica"}else if ctw{"Cognition, Technology & Work"}else if jo{"Journal of Oceanography"}else if geo{"Journal of Geodesy"}else if beeg{"Bulletin of Engineering Geology and the Environment"}else if ggger{"Geomechanics and Geophysics for Geo-Energy and Geo-Resources"}else if bee{"Bulletin of Earthquake Engineering"}else if anthro{"Anthropocene Coasts"}else if red{"Research in Engineering Design"}else if wood{"Wood Science and Technology"}else{"Earth Systems and Environment"}
  let lead=3.8pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:if geo or beeg or ggger{none}else{"1.1"})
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
    counter("earth-table-note").update(0)
    {
      show footnote:f=>{
        counter("earth-table-note").step()
        context{let mark=numbering("a",counter("earth-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<earth-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<earth-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<earth-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){if mode in ("main","complete","title"){let labels=(research:"Research Article",review:"Review Article",short:"Short Contribution",technical:"Technical Note",case:"Case Study",discussion:"Discussion Contribution",topical:"Topical Communication","book-review":"Book Review",letter:"Letter");block(width:100%,below:4pt,text(style:"italic",labels.at(typ,default:"Review Article")))};block(width:100%,below:9pt,text(size:10pt,weight:"bold",meta.title))}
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
  let key(k)=if named{k}else{k+"-blind"}
  let declarations()={
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Funding","funding"),("Competing interests","conflicts"),("Ethics approval","ethics"),("Human and animal research compliance","human-animal-compliance"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Author contributions","author-contributions")){
      if not (portal-target and k in ("author-contributions","conflicts")){
        if k in ("conflicts","funding") or (((agg or ctw or geo or ggger or bee or red or wood) and typ=="research" or anthro and typ in ("research","letter")) and k=="data-availability"){heading(numbering:none,label);s(key(k));parbreak()}else{section(label,key(k))}
      }
    }
  }
  let portal()={
    heading(numbering:none)[Submission declaration information]
    section("Author contributions",key("author-contributions"))
    section("Competing interests",key("conflicts"))
  }
  let highlights=(1,2,3).map(i=>meta.at("article_highlight_"+str(i),default:"")).filter(has)
  let highlight-list()={
    heading(numbering:none)[Article Highlights]
    if highlights.len()>0{list(..highlights.map(v=>[ #v ]))}
    parbreak()
  }
  let abstract()={
    let parts=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if parts.any(present){heading(numbering:none)[Abstract];parts.filter(present).map(s).join([ ]);parbreak()}
    if agg and (parts.any(present) or highlights.len()>0){highlight-list()}
    if present("trial-registration"){block([*Trial registration:* #s("trial-registration")])}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  }
  let title-page()={
    title();identity();let k=key("source-note")
    if present(k){footnote(numbering:n=>"")[#s(k)]}
    if named{section("Acknowledgments","acknowledgements");section("Author note","author-note")}
  }
  let cover-fields=("cover-letter","reviewer-suggestions","reviewer-exclusions","reuse-material")
  let cover()=if named{heading(numbering:none)[Cover letter];s("cover-letter");section("Suggested reviewers","reviewer-suggestions");section("Excluded reviewers","reviewer-exclusions");section("Re-use of material","reuse-material")}
  if mode=="cover"{title-page();cover();return}
  if mode=="declarations"{title();identity();portal();return}
  if mode=="title"{title-page();abstract();return}
  let supplement()={heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);s("supplement");section("Supplementary material captions","supplementary-caption")}
  if mode=="supplement"{title();block(journal);identity();supplement();references();return}
  title-page();abstract()
  if not agg and (ggger or highlights.len()>0){highlight-list()}
  
  counter(footnote).update(0)
  oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let tail()={
      for (label,k) in (("AI use declaration","ai-declaration"),){
        let field=if k in ("sequence-accession","protein-accession"){k}else{key(k)}
        if present(field) or geo{heading(level:2,numbering:none,label);s(field);parbreak()}
      }
    }
    for (i,x) in items.enumerate(){if stop!=none and i==stop{tail()};x}
    if stop==none{tail()}
  },levels:(4,5))
  s("figures");s("tables")
  if present("appendix"){{
    set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))
    if red{
      let content=s("appendix")
      let parts=content.at("children",default:(content,))
      let starts=parts.enumerate().filter(((i,x))=>x.func()==heading and x.at("depth",default:x.at("level",default:1))==1).map(x=>x.first())
      if starts.len()==0{
        set math.equation(numbering:n=>"("+ "A"+str(n)+")")
        counter(math.equation).update(0);content
      }else{
        for (i,at) in starts.enumerate(){
          let letter=numbering("A",i+1)
          let from=if i==0{0}else{at}
          let stop=starts.at(i+1,default:parts.len())
          {
            set math.equation(numbering:n=>"("+letter+str(n)+")")
            counter(math.equation).update(0)
            for x in parts.slice(from,stop){x}
          }
        }
      }
    }else{s("appendix")}
  }}
  section("Additional notes","notes")
  if (portal-target or jo or geo or beeg or ggger or anthro or red or wood) and (present("body") or present("abstract")){declarations()}
  references()
  if not portal-target and not jo and not geo and not beeg and not ggger and not anthro and not red and not wood and (present("body") or present("abstract")){declarations()}
  if portal-target and ("author-contributions","conflicts").any(k=>present(key(k))){
    if mode=="complete"{portal()}else{block([Author contributions and competing interests are supplied through the submission system.])}
  }
  section("Additional figure legends","figure-legends");section("Table legends","table-legends");if mode!="complete"{section("Supplementary material captions","supplementary-caption")}
  if named and cover-fields.any(present){if mode=="complete"{cover()}else{block([The cover letter accompanies the submission separately.])}}
  if ("supplement","supplementary-caption").any(present){if mode=="complete"{supplement()}else{if present("supplement"){block([Supplementary material is supplied separately.])}}}
}
