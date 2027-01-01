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
  let venue="Graefe's Archive for Clinical and Experimental Ophthalmology"
  let lead=3.8pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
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
  show figure.where(kind:image):set figure(alt:"Image not included in separate table file.") if mode=="tables"
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:lead,spacing:lead)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("graefe-table-note").update(0)
    {
      show footnote:f=>{
        counter("graefe-table-note").step()
        context{let mark=numbering("a",counter("graefe-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<graefe-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<graefe-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<graefe-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){
    let kinds=(research:"Research paper",review:"Review article",mini-review:"Mini review",matters-arising:"Matters Arising",brief:"Brief report",editorial:"Editorial")
    block(width:100%,below:5pt,text(size:10pt,kinds.at(meta.at("article_type",default:"research"),default:"Original Article")))
    block(width:100%,below:9pt,text(size:10pt,weight:"bold",meta.title))
    if has(meta.at("research_section",default:"")){block([Research section: #meta.research_section])}
  }
  let identity()=if named{
    let corresponding=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if has(a.at("present_address",default:"")){details.push("Present address: "+a.present_address)}
      if a in corresponding or (corresponding.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    for (k,l) in (("correspondence_address",[Postal address]),("correspondence_phone",[Telephone]),("correspondence_fax",[Fax])){if has(meta.at(k,default:"")){block([#l: #meta.at(k)])}}
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    heading(numbering:none)[Statements and Declarations]
    let pairs=(("Funding","funding"),("Competing interests","conflicts"),("Ethics approval","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Author contributions","author-contributions"))
    for (l,k) in pairs{
      if k in ("funding","conflicts","ethics","author-contributions") or present(safe(k)){
        heading(level:2,numbering:none,l)
        if present(safe(k)){s(safe(k))}else if named and k=="ethics" and meta.at("no_clinical_data",default:false){[The manuscript does not contain clinical studies or patient data.]}else if named and k=="conflicts" and meta.at("no_conflict",default:false){[The authors declare that they have no conflict of interest.]}
        parbreak()
      }
    }
  }
  let kind=meta.at("article_type",default:"research")
  let keymessages()=if present("key-messages") or present("key-messages-known") or present("key-messages-new") or present("body") or present("abstract"){
    heading(numbering:none)[Key messages]
    if present("key-messages"){s("key-messages");parbreak()}
    if present("key-messages-known"){[*What is known:*];parbreak();s("key-messages-known");parbreak()}
    if present("key-messages-new"){[*What is new:*];parbreak();s("key-messages-new");parbreak()}
  }
  let abstract()={
    let parts=(([Purpose],(s("abstract-background"),s("abstract-objectives")).filter(has).join([ ])),([Methods],(s("abstract-study-design"),s("abstract-methods")).filter(has).join([ ])),([Results],s("abstract-results")),([Conclusion],(s("abstract-conclusions"),s("abstract-discussion")).filter(has).join([ ])))
    if present("abstract") or parts.any(x=>has(x.last())){
      if kind in ("matters-arising","brief","editorial") and mode!="complete"{block([The supplied abstract is retained in the complete manuscript; this article type does not require an abstract.])}else{
        heading(numbering:none)[Abstract]
        if present("abstract"){s("abstract");parbreak()}
        for (l,v) in parts{if has(v){[*#l:* #v];parbreak()}}
      }
    }
    if present(safe("trial-registration")){block([Trial registration: #s(safe("trial-registration"))])}
    if kind!="matters-arising" and meta.keywords_list.len()>0{if kind=="editorial" and mode!="complete"{block([Keywords are not required for editorials and remain in the complete manuscript.])}else{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}}
  }
  let tables-capture(content,only:false)={
    let one(f)=context{
      let p=oni-parts(f);let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      pdf.artifact([#metadata((n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<graefe-art>])
      if not only{block([Table #n is supplied separately.])}
    }
    show figure.where(kind:table):f=>if only{pdf.artifact(one(f))}else{one(f)}
    show table:t=>pdf.artifact([#metadata((n:none,body:t,title:none,translated:none,note:none,footnotes:none))<graefe-art>#if not only{block([Table is supplied separately.])}])
    if only{show figure.where(kind:image):f=>pdf.artifact([]);show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none;set heading(bookmarked:false,outlined:false);show image:none;show footnote:none;content}else{content}
  }
  let tables-replay()=context{
    let xs=query(<graefe-art>).map(m=>m.value)
    for (i,x) in xs.enumerate(){
      if i>0{pagebreak(weak:true)}
      if x.n!=none or has(x.title){block(width:100%,sticky:true,[#strong[Table #x.n] #x.title])}
      body-table(x.body)
      if has(x.translated){block(x.translated)}
      if has(x.note){block(x.note)}
      if has(x.footnotes){x.footnotes}
    }
  }
  if mode=="title"{title();identity();if named{section("Title note","source-note");section("Acknowledgements","acknowledgements");section("Author note","author-note")};keymessages();return}
  if mode=="cover"{title();identity();if named{s("cover-letter")};return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");section("Supplemental legends","supplement-legends");references();return}
  if mode=="tables"{title();set footnote.entry(separator:none);show footnote.entry:none;tables-capture({s("body");s("appendix");s("tables")},only:true);tables-replay();return}
  title();identity();section("Title note",safe("source-note"))
  if named{section("Acknowledgements","acknowledgements");section("Author note","author-note")}
  keymessages()
  abstract()
  section("Abbreviations","abbreviations")
  let body-content()=oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)<=2 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods],[Methodology]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)<=items.at(mi).at("depth",default:1))}
    let ai()=if present(safe("ai-declaration")){if mi==none{section("AI use declaration",safe("ai-declaration"))}else{heading(level:calc.min(3,items.at(mi).depth+1),numbering:none)[AI use declaration];s(safe("ai-declaration"));parbreak()}}
    if kind=="matters-arising" and not lower(number-text(b)).starts-with("dear editor"){[Dear Editor,];parbreak()}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};x}
    if stop==none{ai()}
  },levels:(4,5))
  tables-capture({
    body-content()
  s("figures");s("tables")
  if present("appendix"){
    let pieces=s("appendix").at("children",default:(s("appendix"),))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let end=if starts.len()==0{pieces.len()}else{starts.at(i+1,default:pieces.len())}
      counter(heading).update((i,0));counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        set math.equation(numbering:n=>"("+letter+str(n)+")")
        show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if starts.len()==0{heading[Appendix]}
        oni-run-in-headings(pieces.slice(start,end).join(),levels:(4,5))
      }
    }
  }
  })
  section("Additional notes","notes")
  section("Animal care",safe("animal-care"));section("Reporting guidelines","reporting-guidelines");section("Reporting checklist","reporting-checklist")
  if named{section("Preprint","preprint");section("Prior presentation","prior-presentation")}
  if present("body") or present("abstract") or ("funding","conflicts","data-availability","materials-availability","code-availability","author-contributions","ethics","consent").any(k=>present(if named{k}else{k+"-blind"})){declarations()}
  references()
  if mode=="complete"{tables-replay()}
  if kind=="matters-arising" and meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  section("Patient disclosure",safe("patient-disclosure"))
  section("Additional figure legends","figure-legends")
  section("Table legends","table-legends")
  section("Supplementary material captions","supplementary-caption");section("Supplemental legends","supplement-legends")
  if named and present("cover-letter"){if mode=="complete"{section("Cover letter","cover-letter")}else{block([Cover letter is supplied separately.])}}
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
