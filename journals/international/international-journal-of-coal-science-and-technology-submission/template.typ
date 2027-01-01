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
  let lead=5.8pt
  let two=mode in ("main","complete")
  set document(title:meta.title,author:people.map(a=>a.name))
  set columns(gutter:19.1pt)
  set page(paper:"a4",columns:if two{2}else{1},margin:(left:68.28pt,right:68.28pt,top:75.18pt,bottom:64pt),numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:9pt,lang:"en",region:"US",top-edge:.8em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:10.5pt)
  set heading(numbering:(..ns)=>if ns.pos().len()<=3{numbering("1.1",..ns.pos())}else{""})
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(size:9pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:9pt)
  show heading.where(level:2):set text(size:9pt)
  show heading.where(level:3):set text(size:9pt,weight:"bold",style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:7pt,top-edge:.8em,bottom-edge:0pt)
  show footnote.entry:set par(leading:2.4pt,spacing:3pt,first-line-indent:0pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(stroke:(_,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none},inset:(x:3pt,y:3pt),align:center+horizon)
  show figure.caption:set text(size:7.5pt)
  show figure.caption:set par(leading:3.1pt,spacing:3.1pt)
  show table:set text(size:7.5pt)
  show table.cell:set par(leading:3.1pt,spacing:3.1pt,first-line-indent:0pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(center,it))
  let body-table(body)=context{
    let start=here()
    counter("coal-table-note").update(0)
    {
      show footnote:f=>{
        counter("coal-table-note").step()
        context{let mark=numbering("a",counter("coal-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<coal-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<coal-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,text(size:7.5pt,[#super(m.value.mark) #m.value.body]))}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<coal-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,text(size:7.5pt,[#strong(p.number) #p.title]));if p.translated!=none{block(text(size:7.5pt,p.translated))}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:30pt,{set par(leading:18.2pt,justify:false,first-line-indent:0pt);text(size:16pt,weight:"bold",meta.title)})}
  let identity()=if named{
    let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
    let all=people.map(units).flatten().dedup()
    let marked=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    let corr(a)=a in marked or (marked.len()==0 and a==fallback)
    if people.len()>0{block(width:100%,below:6pt,text(size:10.5pt,people.map(a=>{
      let signs=if all.len()>1{units(a).map(u=>str(all.position(x=>x==u)+1)).join(",")}else{""}
      [#a.name#if signs!=""{super(signs)}#if corr(a){[\*]}]
    }).join([, ])))}
    for (i,u) in all.enumerate(){block(width:100%,{set par(leading:8.4pt,spacing:2.6pt);text(size:9pt,style:"italic",[#if all.len()>1{super(str(i+1))}#u])})}
    for a in people{
      let details=("department","location","address","orcid","present_address").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0{block(width:100%,text(size:7.5pt,[#a.name: #details.join("; ")]))}
    }
    section("Contact details","contact-details")
  }
  let contacts()=if named{
    let marked=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let email=a.at("email",default:"")
      let phone=a.at("phone",default:"")
      if has(email) or has(phone){block(width:100%,text(size:7.5pt,[#if a in marked or (marked.len()==0 and a==fallback){[\*Corresponding author. ]}#a.name#if has(phone){[, Tel: #phone]}#if has(email){[, E-mail: #email]}]))}
    }
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:9pt,leading:lead,entry-spacing:2pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  let key(k)=if named{k}else{k+"-blind"}
  let declarations()={
    heading(numbering:none)[Declarations]
    for (label,k) in (("Funding","funding"),("Competing interests","conflicts"),("Author contributions","author-contributions"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Experimental compliance","experimental-compliance"),("Ethics approval","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication")){
      if k=="conflicts" or (k=="experimental-compliance" and typ=="research") or (k=="data-availability" and typ=="research"){heading(numbering:none,label);s(key(k));parbreak()}else{section(label,key(k))}
    }
  }
  let abstract()={
    let parts=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if parts.any(present) or has(meta.at("trial_registration",default:"")){block(width:100%,inset:(x:11.88pt),{
      set text(size:9pt)
      set par(leading:8.4pt,first-line-indent:0pt,justify:true)
      strong[Abstract];h(8pt);parts.filter(present).map(s).join([ ])
      if has(meta.at("trial_registration",default:"")){parbreak();block([Trial registration: #meta.trial_registration])}
    })}
    if meta.keywords_list.len()>0{block(width:100%,inset:(x:11.88pt),text(size:9pt,[*Keywords* #h(8pt) #meta.keywords_list.join([, ])]))}
  }
  let title-page()={
    title();identity();contacts();let k=key("source-note")
    if present(k){footnote(numbering:n=>"")[#s(k)]}
    if named{section("Acknowledgments","acknowledgements");section("Author note","author-note")}
  }
  let cover()=if named{heading(numbering:none)[Cover letter];s("cover-letter")}
  if mode=="cover"{title-page();cover();return}
  if mode=="title"{title-page();abstract();return}
  if mode=="supplement"{title();block([International Journal of Coal Science & Technology]);identity();contacts();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");references();return}
  let front()={
    set par(first-line-indent:0pt,justify:false)
    v(22pt)
    title();identity();contacts()
    if named{section("Acknowledgments","acknowledgements");section("Author note","author-note")}
    abstract();v(18pt)
  }
  if two{
    context if measure(front(),width:458.66pt).height>210mm{
      {set page(columns:1);front()}
    }else{place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,front()))}
    let k=key("source-note");if present(k){footnote(numbering:n=>"")[#s(k)]}
  }else{title-page();abstract()}
  section("List of symbols","symbols")
  counter(footnote).update(0)
  oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let tail()={let safe=key("ai-declaration");if present(safe){heading(level:2,numbering:none)[AI use declaration];s(safe);parbreak()}}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{tail()};x}
    if stop==none{tail()}
  },levels:(4,5))
  s("figures");s("tables")
  if present("appendix"){{
    set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))
    s("appendix")
  }}
  section("Additional notes","notes")
  if present("body") or present("abstract"){declarations()}
  references()
  section("Additional figure legends","figure-legends");section("Table legends","table-legends");section("Supplementary material captions","supplementary-caption")
  if named and present("cover-letter"){if mode=="complete"{cover()}else{block([The cover letter accompanies the submission separately.])}}
  if present("supplement"){if mode=="complete"{section("Supplementary material","supplement")}else{block([Supplementary material is supplied separately.])}}
}
