#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("ethics-statement","consent","ai-declaration","funding","competing-interests"){k+"-blind"}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:.85em,bottom-edge:-.15em)
  set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:6pt)
  set table(align:left+top,stroke:none,inset:(x:5pt,y:4.35pt))
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set math.equation(numbering:"(1)")
  let head(t)=heading(numbering:none,outlined:false,t)
  let sec(k,l,required:false)={if required or has(s(k)){head(l);s(k)}}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let equal=a.filter(x=>x.at("equal_contribution",default:false))
  let title()={set par(first-line-indent:0pt);block(width:100%,text(weight:"bold",size:12pt,meta.title))}
  let identities()=if a.len()>0{
    set par(first-line-indent:0pt)
    for (i,x) in a.enumerate(){
      let degree=g("author_degrees").split(regex("; *")).at(i,default:"")
      block(width:100%,[#x.name#if has(degree){[, #degree]}#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in equal{super("†")}])
      if has(x.at("present_address",default:"")){block(width:100%,[Present address: #x.present_address])}
      if has(x.at("orcid",default:"")){block(width:100%,[ORCID: #x.orcid])}
      if has(x.at("note",default:"")){block(width:100%,x.note)}
    }
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u.name])}
    if equal.len()>1{block(width:100%,[† #equal.map(x=>x.name).join(", ") contributed equally.])}
    for x in a{
      if x.at("corresponding",default:false) or has(x.at("email",default:"")) or has(x.at("address",default:"")) or has(x.at("phone",default:"")){
        block(width:100%,[#if x.at("corresponding",default:false){[Correspondence: ]}#x.name#if has(x.at("address",default:"")){[, #x.address]}#if has(x.at("email",default:"")){[, #x.email]}#if has(x.at("phone",default:"")){[, #x.phone]}])
      }
    }
    if has(s("contact-details")){s("contact-details")}
  }
  let declaration(k,l)=block(width:100%,[#strong(l): #s(k)])
  let title-page()={
    title();identities()
    if has(g("word_count")){block(width:100%,[*Word count:* #g("word_count")])}
    if not meta.is_blind{
      head([Acknowledgements])
      for (k,l) in (("acknowledgements",[Assistance with the study]),("funding",[Financial support and sponsorship]),("competing-interests",[Conflicts of interest]),("presentation",[Presentation])){declaration(k,l)}
    }
  }
  let abstracts()={
    let fields=(("abstract-background",[Background]),("abstract-methods",[Materials and Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]))
    if has(s("abstract")) or fields.any(x=>has(s(x.first()))){
      head([Abstract]);if has(s("abstract")){s("abstract")}
      for (k,l) in fields{if has(s(k)){block(width:100%,[#strong(l): #s(k)])}}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
    if has(s("highlights")){head([Highlights]);s("highlights")}
  }
  let method-statements()={
    declaration("ethics-statement",[Ethical approval])
    declaration("consent",[Patient or volunteer consent])
    if has(s("ai-declaration")){declaration("ai-declaration",[AI disclosure])}
  }
  let sections()={
    let ordered=(("introduction",[Introduction]),("methods",[Materials and Methods]),("theory-calculation",[Theory/Calculation]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusion]))
    let keys=ordered.map(x=>x.first())
    let match-head(h)={
      if h==none{return ()}
      let l=lower(h.body.at("text",default:""))
      if l in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
      if l in ("discussion and conclusions","discussion and conclusion"){return ("discussion","conclusions")}
      let alias=(introduction:"introduction",methods:"methods","materials and methods":"methods","material and methods":"methods","patients and methods":"methods",theory:"theory-calculation",calculation:"theory-calculation","theory/calculation":"theory-calculation",results:"results",discussion:"discussion",conclusion:"conclusions",conclusions:"conclusions")
      let k=alias.at(l,default:none);if k==none{()}else{(k,)}
    }
    let b=s("body")
    let (groups,group)=((),(head:none,items:()))
    for n in if has(b){b.at("children",default:(b,))}else{()}{
      if n.func()==heading and n.depth==1{if group.head!=none or group.items.len()>0{groups.push(group)};group=(head:n,items:())}else{group.items.push(n)}
    }
    if group.head!=none or group.items.len()>0{groups.push(group)}
    let represented=groups.map(g=>match-head(g.head)).flatten()
    let emitted=()
    let needed(k)=has(s(k)) or (k=="methods" and ("ethics-statement","consent","ai-declaration").any(x=>has(s(x))))
    let standalone(k,l)={heading(l);if k=="methods"{method-statements()};if has(s(k)){s(k)};parbreak()}
    for g in groups{
      let matched=match-head(g.head)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>keys.position(x=>x==k)))
        for (k,l) in ordered.slice(0,at){if k not in represented and k not in emitted and needed(k){standalone(k,l);emitted.push(k)}}
      }
      if g.head!=none{g.head}
      for k in matched{if k not in emitted{if k=="methods"{method-statements()};if has(s(k)){s(k);parbreak()}}}
      g.items.join();emitted+=matched;parbreak()
    }
    for (k,l) in ordered{if k not in emitted and needed(k){standalone(k,l);emitted.push(k)}}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);head([References]);if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  // Collect original numbered figures and raw tables only in the separate export.
  let source-art(content) = {

    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading,ref,math.equation,list,enum,parbreak,raw,quote,line,rect,pagebreak):none
    set heading(bookmarked:false,outlined:false)
    show image:none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    content
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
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
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(emph(m.value.mark)) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#if kind==image{[Figure]}else{[Table]} #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:if legends{15.6pt}else{6pt},caption)}
      if x.translated!=none{block(above:if legends{15.6pt}else{6pt},x.translated)}
      if x.note!=none{block(above:if legends{15.6pt}else{6pt},x.note)}
      if not legends{x.footnotes}
    }
  }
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
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  let cover()={
    if not meta.is_blind{
      title();identities()
      head([Cover letter]);s("cover-letter")
      for (k,l) in (("research-registration",[Research registration unique identifying number]),("data-availability",[Data availability statement]),("author-contributions",[Author contribution])){declaration(k,l)}
    }
  }
  let supplemental()={
    title()
    if not meta.is_blind and a.len()>0{block(a.first().name)}
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(supplement:[SDC, Figure],numbering:"1")
    show figure.where(kind:table):set figure(supplement:[SDC, Table],numbering:"1")
    head([Supplemental Digital Content]);s("supplementary");s("supplement-legends")
  }
  if part=="cover"{cover();return}
  if part=="graphical"{title();s("graphical-abstract");return}
  if part=="supplement"{supplemental();refs();return}
  if part in ("figures","tables","legends"){
    set footnote.entry(separator:none)
    show footnote.entry:none
    source-art({sections();s("figures");s("tables");render-appendix()})
    if part=="legends"{set par(leading:15.6pt,spacing:15.6pt);sec("figure-legends",[Figure Legends]);separate-art(image,legends:true)}
    else{separate-art(if part=="tables"{table}else{image})}
    return
  }
  title-page()
  if part=="title"{return}
  if not meta.is_blind and (has(s("body")) or has(s("abstract")) or has(s("abstract-background"))){pagebreak(weak:true)}
  abstracts()
  {
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        if part=="complete" and f.kind==image{f}else{
          pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
          if part!="complete"{block(width:100%,[#f.supplement #n is supplied separately.])}
        }
      }
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);if part!="complete"{block(width:100%)[Table is supplied separately.]}}
    sections();s("figures");s("tables");render-appendix()
  }
  sec("abbreviations",[Abbreviations])
  declaration("funding",[Sources of funding]);declaration("competing-interests",[Conflict of interest disclosure])
  refs()
  context if has(s("figure-legends")) or (part!="complete" and query(<export-art>).any(x=>x.value.kind==image)){
    pagebreak(weak:true);set par(leading:15.6pt,spacing:15.6pt)
    head([Figure Legends]);s("figure-legends");if part!="complete"{separate-art(image,legends:true)}
  }
  if part=="complete"{
    context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);head([Tables]);separate-art(table)}
    if has(s("supplementary")) or has(s("supplement-legends")){pagebreak(weak:true);supplemental()}
    if has(s("graphical-abstract")){pagebreak(weak:true);head([Graphical abstract]);s("graphical-abstract")}
    if not meta.is_blind and ("cover-letter","research-registration","data-availability","author-contributions").any(k=>has(s(k))){pagebreak(weak:true);cover()}
  }else{
    if has(s("supplementary")) or has(s("supplement-legends")){block(width:100%)[Supplemental digital content is supplied separately.]}
    if has(s("graphical-abstract")){block(width:100%)[The graphical abstract is supplied separately.]}
  }
}
