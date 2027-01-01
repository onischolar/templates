#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let key(k)=if named{k}else{k+"-blind"}
  let mode=m("document_part",d:"main")
  let venue="Turkish Journal of Mathematics"
  let marked=people.filter(a=>a.at("corresponding",default:false))
  let fallback=people.find(a=>has(a.at("email",default:"")))
  let corr(a)=if marked.len()>0{a==marked.first()}else{a==fallback}
  let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  let double=m("layout",d:"latex")=="double"
  let fams=if has(m("author_surnames")){m("author_surnames").split(";").map(v=>v.split(" ").filter(has).join(" "))}else{()}
  let family(i,a)=if i < fams.len() and has(fams.at(i)){upper(fams.at(i))}else{""}
  let fullname(i,a)={
    let f=family(i,a);let cs=a.name.clusters();let n=f.clusters().len()
    if n>0 and n <= cs.len() and lower(cs.slice(cs.len() - n).join(""))==lower(f){cs.slice(0,cs.len() - n).join("")+f}else{a.name}
  }
  let runname=if named and people.len()>0{people.enumerate().map(((i,a))=>if has(family(i,a)){family(i,a)}else{a.name}).join(" and ")}else{m("short_title",d:meta.title)}
  set page(paper:if double{"a4"}else{"us-letter"},margin:if double{3cm}else{(top:89pt,bottom:54pt,x:65pt)},header:context{
    let n=counter(page).get().first()
    if n>1{align(center,text(size:9pt,[#runname / Turk J Math]))}
  },footer:context align(if calc.odd(counter(page).get().first()){right}else{left},counter(page).display("1")))
  let size=if double{12pt}else{10pt}
  let lead=if double{15.6pt}else{6pt}
  let font=if double{latin-serif}else{("Latin Modern Roman",)+latin-serif}
  set text(font:font,size:size,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:1pt,first-line-indent:1cm,justify:true)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"page",number-margin:left,number-align:right,number-clearance:7pt) if m("line_numbers",d:true) and mode in ("main","complete")
  set heading(numbering:"1.1.")
  show heading:set text(size:size,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(style:"italic")
  let shared=counter("tjm-statements")
  let statement=figure.where(kind:"theorem").or(figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"algorithm"))
  show heading.where(level:1):h=>{if h.numbering!=none{shared.update(0);counter(math.equation).update(0)};h}
  show statement:set figure(numbering:n=>numbering("1.1",calc.max(1,counter(heading).get().first(default:0)),calc.max(1,shared.get().first())))
  let step-statement(x)={
    if x.func()==figure and x.kind in ("theorem","lemma","proposition","corollary","definition","example","remark","algorithm"){shared.step()}
    x
  }
  let number-statements(doc)=if has(doc){for x in doc.at("children",default:(doc,)){step-statement(x)}}
  show figure.where(kind:"theorem").or(figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary")):f=>{
    set text(style:"italic");show strong:set text(style:"normal");f
  }
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.75pt,spacing:3pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:image):set figure(numbering:n=>if counter(figure.where(kind:image)).final().first()==1{""}else{str(n)})
  show figure.where(kind:table):set figure(numbering:n=>if counter(figure.where(kind:table)).final().first()==1{""}else{str(n)})
  show ref:r=>context{
    let target=r.element
    if target!=none and target.func()==figure and target.kind in (image,table) and counter(figure.where(kind:target.kind)).final().first()==1 and r.form=="normal"{link(r.target,if r.supplement==auto{target.supplement}else{r.supplement})}else{r}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:n=>numbering("(1.1)",calc.max(1,counter(heading).get().first(default:0)),n),number-align:right)
  let table-notes(body)=context{
    let start=here()
    counter("tjm-table-note").update(0)
    {
      show footnote:f=>{
        counter("tjm-table-note").step()
        context{let mark=numbering("a",counter("tjm-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<tjm-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<tjm-table-note>).after(start).before(here()))
      for x in ns{block(width:100%,above:4pt,[#super(x.value.mark) #x.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<tjm-table-note>).any(x=>x.value.loc==e.note.location()){e}}
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  show:oni-figures.with(layout:p=>context{
    let n=if p.kind in (image,table) and counter(figure.where(kind:p.kind)).final().first()==1{if p.kind==image{[Figure]}else{[Table]}}else{p.number}
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,align(center,text(size:10pt,[#strong([#n.]) #p.title#if p.title!=none and not plain(p.title).ends-with("."){[.]}])));if p.translated!=none{block(text(size:10pt,p.translated))}}else{p.captions}}
    if p.above{captions;v(4pt,weak:true)}
    if p.kind==table{table-notes(p.body)}else{p.body}
    if not p.above{v(4pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let part(label,k)=if present(k){heading(numbering:none,label);number-statements(s(k));parbreak()}
  let title()={
    block(width:100%,below:14pt,align(center,text(size:12pt,weight:"bold",meta.title)))
    if has(m("subtitle")){block(width:100%,below:8pt,align(center,text(size:12pt,m("subtitle"))))}
  }
  let authors-top()=if named{
    set par(first-line-indent:0pt,spacing:3pt)
    block(width:100%,below:8pt,align(center,text(size:12pt,people.enumerate().map(((i,a))=>[#fullname(i,a)#if corr(a){super("*")}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join(", "))))
    for (i,u) in orgs.enumerate(){block(width:100%,align(center,text(size:9pt,[#super(str(i+1)) #u])))}
  }
  let contact()=if named and people.len()>0{
    set text(size:9pt);set par(first-line-indent:0pt,spacing:3pt)
    for (i,a) in people.enumerate(){
      if has(a.at("orcid",default:"")){align(center,[#fullname(i,a): #if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid}]);parbreak()}
    }
    let dates=(("Received:",m("received_date")),("Accepted/Published Online:",m("accepted_date")),("Final Version:",m("final_date"))).filter(q=>has(q.last()))
    if dates.len()>0{align(center,text(size:8pt,dates.map(q=>[#q.first() #q.last()]).join("   •   ")));parbreak()}
  }
  let front()={
    set par(first-line-indent:0pt,justify:false)
    align(right,text(size:9pt,[Turk J Math]));v(52pt);title();authors-top();contact()
    let who=if marked.len()>0{marked.first()}else{fallback}
    if (named and who!=none and has(who.at("email",default:""))) or has(m("msc")){
      place(bottom+left,float:true,clearance:6pt,block(width:100%,{
        set text(size:8pt);set par(first-line-indent:0pt,spacing:3pt)
        if named and who!=none and has(who.at("email",default:"")){[\*Correspondence: #who.email];parbreak()}
        if has(m("msc")){[AMS Mathematics Subject Classification: #m("msc")];parbreak()}
      }))
    }
    if present(key("source-note")){footnote(numbering:n=>"")[#s(key("source-note"))]}
    set text(size:if double{12pt}else{9pt});set par(first-line-indent:0pt,justify:true,spacing:5pt)
    let ab=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if ab.any(present){[*Abstract:* #for k in ab{if present(k){number-statements(s(k));parbreak()}}];parbreak()}
    if meta.keywords_list.len()>0{
      let words=meta.keywords_list
      let first=words.first().clusters()
      if first.len()>0{words.at(0)=upper(first.first())+first.slice(1).join("")}
      [*Key words:* #words.join(", ")];parbreak()
    }
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,align(center,[References]))
    if present("bibliography"){render-bib(s("bibliography"),size:if double{12pt}else{9pt},leading:if double{15.6pt}else{5pt},entry-spacing:4pt,hanging-indent:16pt)}else{s("bib_manual")}
  }
  let declarations()={
    if named{part("Acknowledgment and/or disclaimers","acknowledgements");part("Author contributions","author-contributions")}
    part("Declaration of Generative AI and AI-assisted technologies",key("ai-declaration"))
    part("Data availability statement",key("data-availability"))
    if named{part("Pre-print server/online repository","preprint")}
    for (label,k) in (("Funding","funding"),("Conflict of interest","competing-interests"),("Informed consent","consent"),("Ethics","ethics"),("Materials availability","materials-availability"),("Code availability","code-availability")){part(label,key(k))}
  }
  let body()=number-statements(s("body"))
  let appendix()=if present("appendix"){{
    counter(heading).update(0);shared.update(0);counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show statement:set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first(default:0)),calc.max(1,shared.get().first())))
    show heading.where(level:1):h=>{shared.update(0);counter(math.equation).update(0);block(width:100%,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))}
    number-statements(s("appendix"))
  }}
  let only-art(input)={
    if not has(input){return}
    for x in input.at("children",default:(input,)){
      let child=x.at("child",default:none)
      if x.func() in (figure,table,(context none).func()) or (child!=none and child.func()==(context none).func()){x}
    }
  }
  if mode=="figures"{
    {
      show figure:f=>context{
        if f.kind==image{
          let p=oni-parts(f)
          let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
          pdf.artifact([#metadata((n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes}))<tjm-art>])
        }
      }
      show table:none
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote.entry:none
      pdf.artifact({for k in ("body","figures","tables","appendix"){only-art(s(k))}})
    }
    context for (i,r) in query(<tjm-art>).map(x=>x.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      if r.n!=none{block(width:100%,sticky:true,[#r.supplement#if r.n not in (none,""){[ #r.n]}. #if r.title!=none{r.title}])}
      r.body
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
    part("Figure legends","figure-legends");return
  }
  let supplement()={
    title();block(venue);authors-top();contact();heading(numbering:none)[Supplementary material]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    number-statements(s("supplement"));part("Supplementary captions","supplementary-caption")
  }
  if mode=="cover"{title();authors-top();contact();if named{part("Cover letter","cover-letter")};return}
  if mode=="supplement"{supplement();refs();return}
  front();counter(footnote).update(0)
  part("List of symbols","symbols");body();number-statements(s("figures"));number-statements(s("tables"));part("Additional notes","notes")
  declarations();refs();appendix();part("Figure legends","figure-legends");part("Table legends","table-legends")
  if mode=="complete" and present("supplement"){pagebreak(weak:true);supplement()}
  else if present("supplement"){block([Supplementary material is supplied separately.])}
  if mode!="complete" or not present("supplement"){part("Supplementary captions","supplementary-caption")}
  if named and present("cover-letter"){if mode=="complete"{part("Cover letter","cover-letter")}else{block([The cover letter accompanies the submission separately.])}}
}
