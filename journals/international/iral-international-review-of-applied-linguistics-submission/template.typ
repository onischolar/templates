#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"submission")
  let main=mode in ("submission","complete")
  let profile=g("journal_profile",d:"iral")
  let ling=profile=="linguistics"
  let vanguard=profile=="linguistics-vanguard"
  let jhsl=profile=="journal-of-historical-sociolinguistics"
  let lity=profile in ("linguistic-typology","linguistics","journal-of-historical-sociolinguistics")
  let lead=8.7pt
  
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0.5in,leading:lead,spacing:lead,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()<=4{numbering("1.1.1",..n.pos())}else{none})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+12pt,below:lead,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"regular")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let sec(k,h,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,{set par(first-line-indent:0pt,justify:false);align(center,strong(meta.title))})}
  let identity()=if named{
    for a in au{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block([#a.name#if a.at("corresponding",default:false){text("*")}#if units.len()>0{[: #units.join("; ")]}#if has(a.at("email",default:"")){[; #a.email]}#if has(a.at("address",default:"")){[; #a.address]}#if has(a.at("orcid",default:"")){[; ORCID: #a.orcid]}#if has(a.at("present_address",default:"")){[; present address: #a.present_address]}#if a.at("corresponding",default:false){[ (Correspondence)]}])
      if lity or vanguard{for (label,k) in (("Department","department"),("Location","location"),("Telephone","phone"),("Author note","note")){let v=a.at(k,default:"");if has(v){block([#label: #v])}}}
    }
    if vanguard{let equal=au.filter(a=>a.at("equal_contribution",default:false));if equal.len()>1{block([#equal.map(a=>a.name).join(", ") contributed equally to this work.])}}
    if has(s("author-ipa")){sec("author-ipa",[IPA transcriptions of authors’ names])}
    s("author-details");s("author-note")
    

    
  }
  let abstract()={sec("abstract",[Abstract]);if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context{
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(emph(mark))#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(emph(m.value.mark)) #m.value.body])
      }
    }
  }
  let source(note)=if has(note){note;parbreak()}
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      if lity and not jhsl and main{context block(width:100%,sticky:true,[\[Place Table #counter(figure.where(kind:table)).get().first() near here\]])}
      p.words;p.captions;table-body(p.body);source(p.note);p.footnotes
    }
    else{p.body;p.captions;source(p.note);p.footnotes}
  })
  let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          if not lity{
            counter(figure.where(kind:table)).update(0)
            counter(figure.where(kind:image)).update(0)
            counter(math.equation).update(0)
          }
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else if n.pos().len()<=4{letter+"."+n.pos().slice(1).map(str).join(".")}else{none})
            show heading.where(level:1): h=>block(width:100%,above:lead+12pt,below:lead,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show: if lity{it=>it}else{it=>{
              show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
              show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
              set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
              it
            }}
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let capture(content,only:false)={
    show figure.where(kind:image):set figure(alt:"Figure supplied separately")
    show figure.where(kind:table):set figure(alt:"Table supplied separately")
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<export-art>])
      if not only{block(width:100%,align(center,[\[Place #f.supplement #n near here\]]))}
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<export-art>])
      if not only{block([\[Place table near here\]])}
    }
    if only{
      set math.equation(alt:"Equation")
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      if lity{content}else{pdf.artifact(content)}
    }else{content}
  }
  let replay()=context{
    let items=query(<export-art>).map(m=>m.value).filter(x=>(mode!="tables" or x.kind==table) and (mode!="figures" or x.kind==image))
    for (i,x) in items.enumerate(){
      if i>0 or main{pagebreak(weak:true)}
      let cap=if x.title!=none{block(width:100%,below:6pt,sticky:true,[#strong[#if x.kind==table{[Table]}else{[Figure]} #x.n.] #x.title])}
      if x.kind==table{cap;table-body(x.body)}else{align(center,x.body);cap}
      source(x.note);x.translated;x.footnotes
    }
  }
  let contents()={
    let body=s("body")
    let fields=if named{("ethics","consent","ai-methods")}else{("ethics-blind","consent-blind","ai-methods-blind")}
    let method-info=(if lity and not jhsl{fields.slice(0,2)}else{()})+(fields.last(),)
    let labels=("Research ethics","Informed consent","AI use in methods")
    if has(body) and method-info.any(k=>has(s(k))){
      let children=body.at("children",default:(body,))
      let i=children.position(x=>x.func()==heading and lower(number-text(x.body)).contains("method"))
      let statements={for (j,k) in fields.enumerate(){if k in method-info and has(s(k)){block(width:100%,[#strong[#labels.at(j):] #s(k)])}}}
      if i==none{body;statements}else{children.slice(0,i+1).join();statements;children.slice(i+1).join()}
    }else{body}
    s("tables");s("figures")
  }
  let statement-headings=(
    ("acknowledgements","Acknowledgments"),("ethics","Research ethics"),("consent","Informed consent"),
    ("author-contributions","Author contributions"),("ai-disclosure","Use of Large Language Models, AI and Machine Learning Tools"),
    ("conflicts","Conflict of interest"),("funding","Research funding"),("data-availability","Data availability"),
    ("consultant-role","Consultant or advisory role"),("sponsor-role","Role of sponsor"),
    ("employment-leadership","Employment or leadership"),("honorarium","Honorarium"),("patents","Patents"),
    ("other-remuneration","Other remuneration"),("software-availability","Software availability"),("trial-registration","Clinical trial registration")
  )
  let statement(k)={
    let value=if named{s(k)}else if k=="acknowledgements"{none}else{s(k+"-blind")}
    if k=="author-contributions" and g("authorship_responsibility") in ("single","multiple"){
      if g("authorship_responsibility")=="single"{[The author has accepted responsibility for the entire content of this manuscript and approved its submission.]}
      else{[All authors have accepted responsibility for the entire content of this manuscript and approved its submission.]}
      if has(value){parbreak();value}
    }else{value}
  }
  let statement-list()={
    for (i,(k,t)) in statement-headings.enumerate(){
      let val=statement(k)
      if ling and mode=="submission" and k in ("acknowledgements","author-contributions"){if named and has(val){block(text(style:"italic",if k=="acknowledgements"{[Acknowledgments are supplied on the separate title page.]}else{[Author contributions are supplied on the separate title page.]}))}}
      else if jhsl and mode=="submission" and k in ("conflicts","author-contributions"){if named and has(val){block(text(style:"italic",if k=="conflicts"{[Conflict of interest is supplied on the separate title page.]}else{[Author contributions are supplied on the separate title page.]}))}}
      else if has(val) or (not lity and not vanguard and i > 0 and i < 8){heading(numbering:none,outlined:false,t);if has(val){val;parbreak()}}
    }
  }
  let details()={
    if has(g("short_title")){block([Short title: #g("short_title")])}
    if named and has(g("corresponding_academic_title")){block([Corresponding author academic title: #g("corresponding_academic_title")])}
    block([Word count: #g("word_count")])
    block([Number of tables: #g("table_count")])
    block([Number of figures: #g("figure_count")])
    let supp=g("supplement_status")
    block([Supplementary material: #if supp=="yes" or has(s("supplement")){[Yes]}else if supp=="no"{[No]}])
  }
  let declaration()={
    set page(paper:"a4",margin:(x:70.9pt,top:24pt,bottom:24pt),numbering:none)
    set text(font:("Arial",)+latin-sans,size:11pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    align(center,strong[Ethical and Legal Declarations])
    align(center,meta.title)
    v(12pt)
    let rows=statement-headings.enumerate().filter(((i,(k,t)))=>has(statement(k)) or (i > 0 and i < 8))
    table(columns:(127.35pt,325.65pt),stroke:.5pt,inset:5pt,align:top+left,
      table.header([*STATEMENT*],[*TEXT*]),
      ..rows.map(((i,(k,t)))=>(strong(if k=="author-contributions" and vanguard{[Author contributions (for double-anonymized journals: please use initials)]}else if k=="author-contributions"{[Author contributions (initials for double-anonymized papers)]}else{t}),if has(statement(k)){statement(k)}else{[]})).flatten()
    )
  }
  if mode=="declarations"{declaration();return}
  if mode=="supplement"{title();sec("supplement",[Supplementary material]);return}
  if mode=="title"{title();identity();details();if ling and named{sec("acknowledgements",[Acknowledgments]);if has(statement("author-contributions")){heading(numbering:none,outlined:false)[Author contributions];statement("author-contributions")}};if jhsl and named{for (k,name) in (("conflicts","Conflict of interest"),("author-contributions","Author contributions")){heading(numbering:none,outlined:false,name);if has(statement(k)){statement(k);parbreak()}}};return}
  if mode=="cover"{title();if named{identity();sec("cover-letter",[Cover letter])};return}
  if mode=="response"{title();sec("reviewer-response",[Response to reviewers]);return}
  if mode in ("artwork","figures","tables"){set heading(bookmarked:false,outlined:false);set footnote.entry(separator:none);capture({contents();render-appendix()},only:true);replay();return}
  title();identity();abstract();sec("abbreviations",[Abbreviations])
  if lity{contents();render-appendix()}else{capture(contents());capture(render-appendix())}
  statement-list()
  refs()
  if main and not lity{replay()}
  if mode=="complete"{sec("supplement",[Supplementary material]);if named{sec("cover-letter",[Cover letter]);details()};if vanguard{sec("reviewer-response",[Response to reviewers])}}
  else{if vanguard and has(s("reviewer-response")){block([Response to reviewers is supplied separately.])};if has(s("supplement")){block([Supplementary material is supplied separately.])};if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}}
}
