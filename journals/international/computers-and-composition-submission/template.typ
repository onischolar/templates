#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:.5in))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let separate-coi=g("coi_placement",d:"title")=="separate"
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:.5in)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set figure(gap:8pt)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(align:left+top,inset:4pt,stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none})
  show table.cell:set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
  show raw.where(block:true):oni-raw-block
  show footnote.entry:e=>context{if not query(<cac-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here();let tc=counter("cac-table-note");tc.update(0)
    {
      show footnote:f=>context{tc.step();context{let mark=numbering("a",tc.get().first());[#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<cac-table-note>#super(mark)]}}
      body
    }
    context{
      let ns=query(<cac-table-note>).map(m=>m.value).filter(m=>m.owner==owner)
      for m in ns{block(width:100%,above:3pt,[#super(m.mark) #m.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show:oni-figures.with(layout:p=>{
    let caption={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);p.translated}else{p.captions}}
    if p.above{caption}
    if p.kind==table{table-body(p.body)}else{p.body}
    if not p.above{caption}
    if has(p.note){block(p.note)};p.footnotes
  })
  let key(k)=if named{k}else{k+"-blind"}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=block(width:100%,sticky:true,align(center,strong(meta.title)))
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let identity()=if named{
    let all=people.map(units).flatten().dedup()
    align(center,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",all.position(x=>x==u)+1)).join(","))}]).join([, ]))
    for (i,u) in all.enumerate(){block([#super(numbering("a",i+1)) #u])}
    let cs=people.filter(a=>a.at("corresponding",default:false));if cs.len()==0{let a=people.find(a=>has(a.at("email",default:"")));if a!=none{cs=(a,)}}
    for a in people{
      let fields=("department","location","address","email","orcid","phone").map(k=>a.at(k,default:"")).filter(has)
      if fields.len()>0{block([#a.name#if a in cs{[ (Corresponding author)]}: #fields.join("; ")])}
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      if has(a.at("note",default:"")){block(a.note)}
    }
    if has(g("correspondence_address")){block([Correspondence address: #g("correspondence_address")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if has(g("short_title")){block([Short title: #g("short_title")])}
    section("Contact details","contact-details");section("Author note","author-note")
  }
  let interests()=if named or present("conflicts-blind"){heading(numbering:none)[Declaration of competing interests];s(key("conflicts"))}
  let title-page()={title();identity();if named{section("Acknowledgments","acknowledgements");if not separate-coi{interests()};section("CRediT author contribution statement","author-contributions");section("Author biographies","biography")}}
  let abstract()={heading(numbering:none)[Abstract];s("abstract");if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}}
  let declarations()={
    if named and mode=="manuscript"{section("CRediT author contribution statement","author-contributions")}else if not named{section("CRediT author contribution statement","author-contributions-blind")}
    if present(key("funding")){section("Funding",key("funding"))}else if g("no_funding",d:false){heading(numbering:none)[Funding];[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}
    section("Ethical considerations",key("ethics"));section("Consent to participate",key("consent-participate"));section("Consent for publication",key("consent-publication"));section("Consent",key("consent"))
    heading(numbering:none)[Data availability];s(key("data-availability"));parbreak()
    section("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process",key("ai-declaration"))
  }
  let body-with-ai()={
    let b=s("body");let k=key("ai-methods")
    if not present(k){return b}
    let bits=if has(b){b.at("children",default:(b,))}else{()}
    let i=bits.position(x=>x.func()==heading and x.at("depth",default:1)==1 and lower(number-text(x.body)) in ("method","methods","methodology"))
    let stop=if i==none{none}else{range(i+1,bits.len()).find(j=>bits.at(j).func()==heading and bits.at(j).at("depth",default:1)==1)}
    if stop==none{b;section("Use of AI in methods",k)}else{bits.slice(0,stop).join();heading(level:2)[Use of AI in methods];s(k);parbreak();bits.slice(stop).join()}
  }
  let references()=if present("bibliography") or present("bib_manual"){
    pagebreak(weak:true);heading(numbering:none)[References];if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){
    let ap=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(ap.len()).filter(i=>ap.at(i).func()==heading and ap.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true);let letter=numbering("A",i+1);let start=if i==0{0}else{cuts.at(i)};let stop=cuts.at(i+1,default:ap.len())
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);counter(heading).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")});set figure(numbering:n=>letter+"."+str(n));set math.equation(numbering:n=>"("+letter+"."+str(n)+")")
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #letter. #h.body]))
        if cuts.len()==0{heading[Appendix]};ap.slice(start,stop).join()
      }
    }
  }
  let contents()={body-with-ai();s("tables");s("figures");appendix()}
  let only-art(input)=if has(input){for x in input.at("children",default:(input,)){let child=x.at("child",default:none);if x.func() in (figure,table,(context none).func()) or (child!=none and child.func()==(context none).func()){x}}}
  let capture(body,only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f);let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
      let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      let body=if p==none{f.body}else{p.body}
      pdf.artifact([#metadata((n:n,body:body,title:cap,supplement:f.supplement,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{[]}else{p.footnotes}))<cac-art>])
      if not only{block(width:100%,sticky:false,[#if n!=none{[#f.supplement #n. ]}#cap]);if p!=none{p.translated;p.note;p.footnotes};block([This figure is supplied separately.])}
    }
    if only{
      show figure.where(kind:table):none
      show table:none
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none;show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let artwork(captions:false)=context{
    for (i,r) in query(<cac-art>).map(m=>m.value).enumerate(){
      if i>0 and not captions{pagebreak(weak:true)}
      if not captions{r.body}
      block(width:100%,sticky:true,[#if r.n!=none{[#r.supplement #r.n. ]}#r.title]);r.translated;r.note;r.footnotes
    }
  }
  let supplement()={heading(numbering:none)[Supplementary material];title();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);set figure(numbering:"S1");s("supplement");section("Supplementary file captions","supplementary-caption")}
  let highlights()={heading(numbering:none)[Highlights];s("highlights")}
  let cover()={heading(numbering:none)[Cover letter];title();if named{identity()};s(key("cover-letter"))}
  if mode=="title"{title-page();return}
  if mode=="declaration"{title();interests();return}
  if mode=="biography"{if named{title();section("Author biographies","biography")};return}
  if mode=="highlights"{highlights();return}
  if mode=="cover"{cover();return}
  if mode=="supplement"{supplement();return}
  if mode in ("figures","captions"){
    {show footnote.entry:none;capture({for k in ("body","tables","figures"){only-art(s(k))};appendix()},only:true)}
    artwork(captions:mode=="captions");if mode=="captions"{section("Additional figure captions","figure-legends")};return
  }
  if mode=="review-copy"{title-page();if separate-coi or (not named and present("conflicts-blind")){interests()};pagebreak(weak:true)}else{title();identity()}
  abstract();if mode=="manuscript"{capture(contents())}else{contents()}
  section("Additional notes","notes");section("Additional figure captions","figure-legends");section("Additional table notes","table-legends");declarations();references()
  if mode=="review-copy"{
    if present("highlights"){pagebreak(weak:true);highlights()}
    if present("supplement") or present("supplementary-caption"){pagebreak(weak:true);supplement()}
    if present(key("cover-letter")){pagebreak(weak:true);cover()}
  }else{
    if named and present("acknowledgements"){block([Acknowledgments are supplied on the separate title page.])}
    if not named and present("conflicts-blind"){block([The competing interest statement accompanies submission separately.])}
    if named and present("conflicts"){block(if separate-coi{[Competing interests are supplied in the separate declaration.]}else{[Competing interests are supplied on the separate title page.]})}
    if named and present("biography"){block([Author biographies are supplied with the title page.])}
    if present("highlights"){block([Highlights are submitted separately.])}
    if present("supplement") or present("supplementary-caption"){section("Supplementary captions","supplementary-caption");block([Supplementary material is submitted separately.])}
    if present(key("cover-letter")){block([The cover letter accompanies the submission separately.])}
  }
}
