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
  let venue="Ars Mathematica Contemporanea"
  let marked=people.filter(a=>a.at("corresponding",default:false))
  let fallback=people.find(a=>has(a.at("email",default:"")))
  let corr(a)=a in marked or (marked.len()==0 and fallback==a)
  let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(width:165mm,height:235mm,margin:(inside:22mm,outside:16mm,top:20mm,bottom:20mm),header:context{
    let n=counter(page).get().first()
    if n>1{
      let rt=if calc.odd(n){m("short_title",d:meta.title)}else{venue}
      grid(columns:(1fr,5fr,1fr),align:(left,center,right),if calc.even(n){str(n)}else{[]},text(size:9pt,rt),if calc.odd(n){str(n)}else{[]})
    }
  })
  set text(font:latin-serif,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:2pt,first-line-indent:15pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:10pt,below:8pt,sticky:true)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(size:10pt)
  let shared=counter("amc-statements")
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
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:n=>numbering("(1.1)",calc.max(1,counter(heading).get().first(default:0)),n),number-align:right)
  let table-notes(body)=context{
    let start=here()
    counter("amc-table-note").update(0)
    {
      show footnote:f=>{
        counter("amc-table-note").step()
        context{let mark=numbering("a",counter("amc-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<amc-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<amc-table-note>).after(start).before(here()))
      for x in ns{block(width:100%,above:4pt,[#super(x.value.mark) #x.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<amc-table-note>).any(x=>x.value.loc==e.note.location()){e}}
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
    block(width:100%,below:14pt,align(center,text(size:17pt,weight:"bold",meta.title)))
    if has(m("subtitle")){block(width:100%,below:8pt,align(center,text(size:12pt,m("subtitle"))))}
  }
  let authors-top()=if named{
    set par(first-line-indent:0pt,spacing:4pt)
    for (i,a) in people.enumerate(){
      block(width:100%,align(center,text(size:11pt,weight:"bold",[#a.name#if corr(a){super("*")}])))
      let fields=units(a)+("department","location","address").map(k=>a.at(k,default:"")).filter(has)
      if fields.len()>0{block(width:100%,align(center,emph(fields.dedup().join(", "))))}
      v(6pt)
    }
  }
  let contact()=if named{
    set text(size:8pt);set par(leading:2.5pt,spacing:3pt,first-line-indent:0pt)
    if present("acknowledgements"){s("acknowledgements");parbreak()}
    if people.any(corr){[Corresponding author: #people.filter(corr).map(a=>a.name).join(", ")];parbreak()}
    let addresses=people.filter(a=>has(a.at("email",default:"")))
    if addresses.len()>0{[E-mail addresses: #addresses.map(a=>[#a.email (#a.name)]).join(", ")];parbreak()}
  }
  let front()={
    set par(first-line-indent:0pt,justify:false)
    align(center,text(size:9pt,[ARS MATHEMATICA CONTEMPORANEA]));v(26pt);title();authors-top()
    if named and (people.len()>0 or present("acknowledgements")){place(bottom+left,float:true,clearance:6pt,block(width:100%,contact()))}
    if present(key("source-note")){footnote(numbering:n=>"")[#s(key("source-note"))]}
    let ab=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if ab.any(present){block(width:100%,{
      strong[Abstract];parbreak()
      for k in ab{if present(k){number-statements(s(k));parbreak()}}
    })}
    if meta.keywords_list.len()>0{block(width:100%,text(size:9pt,[#emph[Keywords:] #meta.keywords_list.join(", ")]))}
    block(width:100%,text(size:9pt,[#emph[Math. Subj. Class. (2020):] #m("msc")]))
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,align(center,[References]))
    if present("bibliography"){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:3pt,hanging-indent:16pt)}else{s("bib_manual")}
  }
  let declarations()={
    for (label,k) in (("Author contributions","author-contributions"),("Competing interests","competing-interests"),("Funding","funding"),("Data availability","data-availability"),("Ethics","ethics"),("Consent","consent"),("Materials availability","materials-availability"),("Code availability","code-availability")){if present(key(k)){part(label,key(k))}}
    if named and people.any(a=>has(a.at("orcid",default:""))){heading(numbering:none)[ORCID iDs];for a in people{if has(a.at("orcid",default:"")){block([#a.name: #if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid}])}}}
  }
  let body()=oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[Materials and Methods],[Methodology]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ai()=if present(key("ai-declaration")){heading(level:2,numbering:none)[AI use declaration];s(key("ai-declaration"));parbreak()}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};step-statement(x)}
    if stop==none{ai()}
  },levels:(4,5))
  let appendix()=if present("appendix"){{
    counter(heading).update(0);shared.update(0);counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show statement:set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first(default:0)),calc.max(1,shared.get().first())))
    show heading.where(level:1):h=>{shared.update(0);block(width:100%,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))}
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
          pdf.artifact([#metadata((n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes}))<amc-art>])
        }
      }
      show table:none
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote.entry:none
      pdf.artifact({for k in ("body","figures","tables","appendix"){only-art(s(k))}})
    }
    context for (i,r) in query(<amc-art>).map(x=>x.value).enumerate(){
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
