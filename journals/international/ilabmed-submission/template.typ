#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,[],[ ],"",())
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let safe(k)=s(if meta.is_blind{k+"-blind"}else{k})
  let part=g("document_part",d:"initial")
  let article=g("article_type",d:"original")
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.affiliation_list).flatten().dedup(key:u=>u.name)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show:oni-figures
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},inset:4pt)
  set footnote(numbering:"1")
  let sec(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let stmt(k,t,required:false)=if has(safe(k)) or required{heading(numbering:none,t);safe(k)}
  let front()={
    block(width:100%,below:12pt,sticky:true,strong(meta.title))
    if authors.len()>0{
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      if corr.len()==0{let c=authors.find(a=>has(a.at("email",default:"")));if c!=none{corr=(c,)}}
      block(above:4pt,below:6pt,authors.map(a=>{
        let ix=a.affiliation_list.map(u=>units.position(x=>x.name==u.name)+1).dedup()
        [#a.name#if ix.len()>0{super(ix.map(str).join(","))}#if a in corr{super(sym.ast)}#if has(a.at("present_address",default:"")) or has(a.at("note",default:"")){footnote([#if has(a.at("present_address",default:"")){[Present address: #a.present_address]}#if has(a.at("note",default:"")){a.note}])}]
      }).join(", "))
      for (i,u) in units.enumerate(){block([#super(str(i+1)) #u.name])}
      for a in authors{if has(a.at("email",default:"")){block([#if a in corr{[Correspondence: ]}#a.name, #a.email])};if has(a.at("orcid",default:"")){block([#a.name: #a.orcid])}}
    }
    if (not meta.is_blind and has(s("acknowledgements"))) or has(safe("funding")){
      heading(numbering:none)[Acknowledgments]
      if not meta.is_blind{s("acknowledgements")}
      if has(safe("funding")){block([#strong[Funding:] #safe("funding")])}
    }
    stmt("data-availability",[Data availability statement],required:has(s("body")))
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    stmt("competing-interests",[Conflict of interest disclosure],required:has(s("body")))
    stmt("ethics-statement",[Ethics approval]);stmt("consent-participate",[Consent to participate]);stmt("consent-publication",[Consent for publication]);stmt("permission",[Permission to reproduce material])
    stmt("author-contributions",[Author contributions (CRediT)],required:has(s("body")))
  }
  let abstract()={
    let ks=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or ks.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract];s("abstract")
      for (k,l) in ks{if has(s(k)){if article=="original"{block([#strong(l): #s(k)])}else{block(s(k))}}}
    }
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
    sec("practitioner-points",[Practitioner Points])
  }
  let ai(level:2)=if has(safe("ai-disclosure")){heading(numbering:none,level:level)[AI disclosure];safe("ai-disclosure")}
  let body()={
    let b=s("body");let nodes=if has(b){b.fields().at("children",default:(b,))}else{()}
    let inside=false;let done=false
    for e in nodes{
      if e.func()==heading and e.fields().at("depth",default:0)==1{
        if inside and not done{ai();done=true}
        inside=e.body in ([Methods],[Materials and methods],[Materials and Methods],[Methodology])
      }
      e
    }
    if not done{ai(level:if inside{2}else{1})}
  }
  show footnote.entry:f=>context {if not query(<hidden-ilab-note>).any(m=>m.value==f.note.location()){f}}
  let capture(content,mode:"inline",scope:"main")={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,scope:scope))<ilab-art>])
      if mode=="inline"{f}
    }
    show table:t=>if mode=="inline"{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],scope:scope))<ilab-art>])}
    if mode=="hidden"{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-ilab-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let art(kind,legends:false,only-main:true)=context{
    let items=query(<ilab-art>).map(m=>m.value).filter(x=>x.kind==kind and (not only-main or x.scope=="main"))
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{x.body}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let appendix()=if has(s("appendix")){
    let d=s("appendix");let ns=d.fields().at("children",default:(d,));let starts=range(ns.len()).filter(i=>ns.at(i).func()==heading and ns.at(i).fields().at("depth",default:1)==1)
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())})
    let section(c,l)={
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      set figure(numbering:n=>l+str(n));set math.equation(numbering:n=>"("+l+str(n)+")")
      c
    }
    if starts.len()==0{heading[Appendix];section(d,"A")}else{for (i,st) in starts.enumerate(){ns.at(st);let stop=starts.at(i+1,default:ns.len());section(((if i==0{ns.slice(0,st)}else{()})+ns.slice(st+1,stop)).join(),numbering("A",i+1))}}
  }
  let graph()={
    if has(s("graphical-abstract")){
      show figure.where(kind:image):f=>context{
        let p=oni-parts(f)
        if p==none{f.body;if f.caption!=none{block(f.caption.body)}}
        else{p.body;if p.title!=none{block(p.title)};if p.note!=none{block(p.note)};if p.translated!=none{block(p.translated)};p.footnotes}
      }
      s("graphical-abstract")
    }
    if has(g("graphical_abstract_note")){block(g("graphical_abstract_note"))}
  }
  if part=="title-page"{front();return}
  if part=="graphical-abstract"{graph();return}
  if part=="appendix"{appendix();return}
  if part=="supplement"{sec("supplement",[Supplementary information]);return}
  if part in ("figures","tables"){
    capture({body();s("figures");s("tables")},mode:"hidden")
    art(if part=="figures"{image}else{table},only-main:true)
    return
  }
  front()
  if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}
  abstract()
  capture({body();s("figures");s("tables")},mode:if part=="revision"{"omit"}else{"inline"})
  sec("abbreviations",[Abbreviations])
  if has(s("bibliography")) or has(s("bib_manual")){heading(numbering:none)[References];if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,hanging-indent:1.5em)}else{s("bib_manual")}}
  context if query(<ilab-art>).any(x=>x.value.kind==image and x.value.scope=="main") or has(s("figure-legends")){heading(numbering:none)[Figure legends];art(image,legends:true);s("figure-legends")}
  if part=="complete"{appendix();sec("supplement",[Supplementary information]);if has(s("graphical-abstract")) or has(g("graphical_abstract_note")){heading(numbering:none)[Graphical abstract];graph()}}
  else{capture(appendix(),mode:"hidden",scope:"appendix")}
}
