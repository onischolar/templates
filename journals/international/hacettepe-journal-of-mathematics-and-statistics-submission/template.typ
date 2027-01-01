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
  let venue="Hacettepe Journal of Mathematics and Statistics"
  let marked=people.filter(a=>a.at("corresponding",default:false))
  let fallback=people.find(a=>has(a.at("email",default:"")))
  let corr(a)=a in marked or (marked.len()==0 and fallback==a)
  let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:3cm,header:context{
    let n=counter(page).get().first()
    if n>1{
      let title=if calc.odd(n) or not named{m("short_title",d:meta.title)}else if people.len()>2{people.first().name+", et al."}else{people.map(a=>a.name).join(", ")}
      grid(columns:(1fr,5fr,1fr),align:(left,center,right),if calc.even(n){str(n)}else{[]},text(size:10pt,title),if calc.odd(n){str(n)}else{[]})
    }
  })
  set text(font:("Latin Modern Roman","New Computer Modern")+latin-serif,size:11pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:2.55pt,spacing:3pt,first-line-indent:1em,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt)
  show heading.where(level:1).or(heading.where(level:2)):set block(width:100%,above:9pt,below:7pt,sticky:true)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(size:11pt)
  show heading.where(level:3):h=>context{strong([#if h.numbering!=none{[#counter(heading).display(h.numbering) ]}#h.body. ])}
  show heading.where(level:4).or(heading.where(level:5)):set heading(numbering:none)
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  let shared=counter("hjms-statements")
  let statement=figure.where(kind:"theorem").or(figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"algorithm"))
  show heading.where(level:1):h=>{if h.numbering!=none{shared.update(0)};h}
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
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)",number-align:right)
  let table-notes(body)=context{
    let start=here()
    counter("hjms-table-note").update(0)
    {
      show footnote:f=>{
        counter("hjms-table-note").step()
        context{let mark=numbering("a",counter("hjms-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<hjms-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<hjms-table-note>).after(start).before(here()))
      for x in ns{block(width:100%,above:4pt,[#super(x.value.mark) #x.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<hjms-table-note>).any(x=>x.value.loc==e.note.location()){e}}
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  show:oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,align(center,text(size:10pt,[#strong([#p.number.]) #p.title#if p.title!=none and not plain(p.title).ends-with("."){[.]}])));if p.translated!=none{block(text(size:10pt,p.translated))}}else{p.captions}}
    if p.above{captions;v(4pt,weak:true)}
    if p.kind==table{table-notes(p.body)}else{p.body}
    if not p.above{v(4pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let part(label,k)=if present(k){heading(numbering:none,label);number-statements(s(k));parbreak()}
  let title()={
    block(width:100%,below:18pt,align(center,text(size:17.28pt,weight:"bold",meta.title)))
    if has(m("subtitle")){block(width:100%,below:8pt,align(center,text(size:12pt,m("subtitle"))))}
  }
  let authors-top()=if named{
    set par(first-line-indent:0pt,spacing:3pt)
    block(width:100%,below:8pt,align(center,text(size:12pt,people.map(a=>[#a.name#if corr(a){super("*")}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join(", "))))
    for (i,u) in orgs.enumerate(){block(width:100%,align(center,text(size:9pt,[#super(str(i+1)) #u])))}
  }
  let contact()=if named and people.len()>0{
    if people.any(corr){[Corresponding author: #people.filter(corr).map(a=>a.name).join(", ")];parbreak()}
    for a in people{
      let fields=("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
      if fields.len()>0{[#a.name: #fields.join("; ")];parbreak()}
    }
  }
  let front()={
    set par(first-line-indent:0pt,justify:false)
    grid(columns:(1fr,1fr),align:(left,right),text(size:12pt,weight:"bold",[Hacettepe Journal of#linebreak()Mathematics & Statistics]),text(size:10pt,[Hacet. J. Math. Stat.#linebreak()#(if m("article_type",d:"research")=="survey"{"Survey Article"}else{"Research Article"})]))
    v(20pt);title();authors-top()
    if named and people.len()>0{place(bottom+left,float:true,clearance:6pt,block(width:100%,{
      set text(size:9pt);set par(leading:2.75pt,spacing:3pt,first-line-indent:0pt);contact()
    }))}
    if present(key("source-note")){footnote(numbering:n=>"")[#s(key("source-note"))]}
    let ab=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if ab.any(present) or has(m("abstract_citation_note")){block(width:100%,{
      align(center,strong[Abstract]);parbreak()
      for k in ab{if present(k){number-statements(s(k));parbreak()}}
      if has(m("abstract_citation_note")){[#text("[")#m("abstract_citation_note")#text("]")]}
    })}
    block(width:100%,[*Mathematics Subject Classification (2020).* #m("msc")])
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords.* #meta.keywords_list.join(", ")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,align(center,[References]))
    if present("bibliography"){render-bib(s("bibliography"),size:11pt,leading:2.55pt,entry-spacing:3pt,hanging-indent:16pt)}else{s("bib_manual")}
  }
  let declarations()={
    if named{heading(numbering:none)[Acknowledgements];s("acknowledgements");parbreak()}
    for (label,k) in (("Author contributions","author-contributions"),("Conflict of interest statement","competing-interests"),("Funding","funding"),("Data availability","data-availability")){
      block(width:100%,[ *#(label + ".")* #s(key(k)) ])
    }
    for (label,k) in (("Ethics","ethics"),("Consent","consent"),("Materials availability","materials-availability"),("Code availability","code-availability")){if present(key(k)){block(width:100%,[*#(label + ".")* #s(key(k))])}}
  }
  let body()=oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[Materials and Methods],[Methodology]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ai()=if present(key("ai-declaration")){heading(level:2,numbering:none)[AI use declaration];s(key("ai-declaration"));parbreak()}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};step-statement(x)}
    if stop==none{ai()}
  },levels:(3,4,5))
  let appendix()=if present("appendix"){{
    counter(heading).update(0);shared.update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show statement:set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first(default:0)),calc.max(1,shared.get().first())))
    show heading.where(level:1):h=>{shared.update(0);block(width:100%,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))}
    oni-run-in-headings(number-statements(s("appendix")),levels:(3,4,5))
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
          pdf.artifact([#metadata((n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes}))<hjms-art>])
        }
      }
      show table:none
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote.entry:none
      pdf.artifact({for k in ("body","figures","tables","appendix"){only-art(s(k))}})
    }
    context for (i,r) in query(<hjms-art>).map(x=>x.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      if r.n!=none{block(width:100%,sticky:true,[#r.supplement #r.n. #if r.title!=none{r.title}])}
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
