#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let mode=meta.at("document_part",default:"main")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let key(k)=if named{k}else{k+"-blind"}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:26mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,justify:true,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set heading(numbering:none)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt)
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set text(size:12pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:4pt,align:left+top)
  show table:set text(size:12pt)
  show table.cell:set par(leading:4pt,spacing:4pt)
  let part(label,k,required:false)=if has(s(k)) or required{heading(numbering:none,label);s(k);parbreak()}
  let title-info(include-abstract:true)={
    block(width:100%,below:12pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))
    if has(meta.at("running_title",default:"")){block([*Running title:* #meta.running_title])}
    if people.len()>0{
      let marked=people.filter(a=>a.at("corresponding",default:false))
      let fallback=people.find(a=>has(a.at("email",default:"")))
      let corr(a)=a in marked or (marked.len()==0 and a==fallback)
      block([#people.map(a=>[#a.name#if corr(a){super("*")}]).join(", ")])
      for a in people{
        let us=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
        let fields=("department","location","address","postal_code","country","state").map(k=>a.at(k,default:"")).filter(has).dedup()
        block([#a.name: #us.join("; ") #if fields.len()>0{[; #fields.join(", ")]}#if corr(a){[; *Corresponding author*]}#if has(a.at("email",default:"")){[; #link("mailto:"+a.email,a.email)]}#if has(a.at("orcid",default:"")){[; ORCID: #a.orcid]}])
      }
    }
    if include-abstract{part("Abstract","abstract");if meta.keywords_list.len()>0 {block([*Keywords:* #meta.keywords_list.join("; ")])};block([*MSC 2020:* #meta.at("msc",default:"")])}
  }
  let statements()={
    heading(numbering:none)[Author statements]
    part("Acknowledgements",key("acknowledgements"))
    part("Funding information",key("funding"))
    part("Author contribution",key("author-contributions"),required:true)
    part("Conflict of interest",key("conflicts"),required:true)
    part("Informed consent",key("consent"))
    part("Ethical approval",key("ethics"))
    part("Data availability statement",key("data-availability"),required:true)
    part("Additional ethical and legal statements",key("additional-declarations"))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){heading(numbering:none)[References];if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:5pt,entry-spacing:6pt,hanging-indent:18pt)}else{s("bib_manual")}}
  let supplementary()={title-info(include-abstract:false);heading(numbering:none)[Supplemental material];set figure(numbering:"S1");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);s("supplement");part("Supplemental captions","supplementary-caption")}
  if mode=="statements"{title-info(include-abstract:false);statements();return}
  if mode=="supplement"{supplementary();refs();return}
  if mode=="title"{title-info();return}
  title-info()
  let b=s("body")
  let items=if has(b){b.at("children",default:(b,))}else{()}
  let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
  let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
  let disclosure()=part("AI use declaration",key("ai-declaration"))
  for (i,x) in items.enumerate(){if stop!=none and i==stop{disclosure()};x}
  if stop==none{disclosure()}
  s("figures");s("tables")
  if has(s("appendix")){{counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix]);s("appendix")}}
  part("Additional notes","notes")
  refs()
  part("Figure legends","figure-legends");part("Table captions","table-legends")
  if mode=="complete"{pagebreak(weak:true);statements();if has(s("supplement")){pagebreak(weak:true);supplementary()}else{part("Supplemental captions","supplementary-caption")}}else if has(s("supplementary-caption")){part("Supplemental captions","supplementary-caption")}
}
