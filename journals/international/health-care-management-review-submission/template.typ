#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("ethics-statement","competing-interests","consent-participate","funding","author-contributions") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      pagebreak(weak:true)
      heading(numbering:none,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:36pt)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    set par(first-line-indent:0pt)
    let val=g("correspondence")
    if has(val){block(width:100%,val)}
    if has(s("contact-details")){s("contact-details");parbreak()}
    let c=a.filter(x=>x.at("corresponding",default:false))
    if c.len()==0{let e=a.filter(x=>has(x.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x in c{[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:12pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    set par(first-line-indent:0pt)
    align(center,{
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,align(center,meta.title)))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(x.at("degree",default:"")){[, #x.degree]}#if has(x.at("position",default:"")){[, #x.position]}#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    })
    contact()
  }
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:(amount:.5in,all:true))
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:21pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):h=>strong([#h.body. ])
  show heading.where(level:4):h=>strong(emph([#h.body. ]))
  show heading.where(level:5):h=>emph([#h.body. ])
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:12pt)
  set footnote.entry(separator:none)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let source-art(content, main:false, eaddenda:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,eaddenda:eaddenda))<export-art>])
      if main and not eaddenda{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[appears after the references.]}else{[is supplied separately.] }])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],eaddenda:eaddenda))<export-art> #if main and not eaddenda{block([Table appears after the references.])}])
    if main{content}else{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }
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
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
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
  let separate-art(kind, legends:false, tail:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.eaddenda)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,[#strong([Table #x.n])#linebreak()#if x.title!=none{emph(x.title)}])}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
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
          {
            counter(figure.where(kind:image)).update(0)
            counter(figure.where(kind:table)).update(0)
            counter(math.equation).update(0)
            set figure(numbering:n=>letter+"."+str(n))
            set math.equation(numbering:n=>"("+letter+"."+str(n)+")")
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:8.7pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  let title-line()=if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,align(center,meta.title)))}
  let title-page()={
    if meta.is_blind{title-line()}else{author-front()}
    if not meta.is_blind{
      sec("author-note",[Author Note])
      sec("author-contributions",[Author Contributions])
      sec("acknowledgements",[Acknowledgments])
      heading(numbering:none,[Conflicts of Interest and Source of Funding])
      if has(s("competing-interests")){s("competing-interests")}else if g("conflict_status")=="none"{[None declared.]}
      if has(s("funding")){parbreak();s("funding")}
    }
    if not meta.is_blind and has(g("phone")){block([Telephone: #g("phone")])}
  }
  let extras()={
    if has(s("ethics-statement")){parbreak();block([*Ethics statement:* #s("ethics-statement")])}
    if has(s("consent-participate")){block([*Informed consent:* #s("consent-participate")])}
                  }
  let manuscript-body()={
    let body=oni-run-in-headings(s("body"),levels:(3,4,5))
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<export-hidden-note>]);[(#f.body)]}
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let is-method(e)=e.func()==heading and e.at("depth",default:0)==1 and e.body in ([Method],[Methods],[Materials and Methods],[Methodology])
    set heading(numbering:none)
    let mi=nodes.position(is-method)
    let stop=if mi==none{none}else{range(mi+1,nodes.len()).find(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)<=1)}
    let end=if stop==none{nodes.len()}else{stop}
    for (j,e) in nodes.enumerate(){
      if j==mi{sec("theory",[Theory])}
      e
      if mi!=none and j==end - 1{extras()}
    }
    if mi==none{sec("theory",[Theory]);extras()}
  }
  if part=="title-page"{title-page();return}
  if part=="cover-letter"{title-line();block([Article type: #g("article_type",d:"original")]);if not meta.is_blind{sec("cover-letter",[Cover letter])};return}
  if part in ("figures","tables","captions","supplement"){
    set footnote.entry(separator:none)
    source-art(manuscript-body());source-art(s("tables"));source-art(s("figures"));source-art(render-appendix())
    if part=="supplement"{sec("supplementary",[Supplementary material]);bib([References],12pt,15.6pt)}
    else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{s("figure-legends")}}
    return
  }
  let art=g("article_type",d:"original")
  if not meta.is_blind{
    title-page()
    pagebreak(weak:true)
  }
  let running=g("short_title")
  set page(header:context{
    set par(first-line-indent:0pt)
    let start=query(<blind-title-start>).first(default:none)
    let n=if start==none{here().page()}else{here().page() - start.location().page() + 1}
    grid(columns:(1fr,auto),upper(running),str(n))
  })
  [#metadata(none)<blind-title-start>]
  title-line()
  if has(running){align(center,running)}
  let orig=(("abstract-background","Background"),("abstract-purpose","Purpose"),("abstract-methods",if art=="review"{"Methods"}else{"Methodology/Approach"}),("abstract-results","Results"),("abstract-conclusions","Conclusion"))
  let crit=(("abstract-issue","Issue"),("abstract-critical-analysis","Critical Theoretical Analysis"),("abstract-insight","Insight/Advance"))
  let ap=if art=="critical"{crit}else if art=="review"{orig.slice(0,4)}else{orig}
  let excluded=(orig+crit).filter(x=>x not in ap)
  if (ap+excluded).any(x=>has(s(x.first()))) or has(s("abstract")) or has(s("abstract-practice-implications")) or meta.keywords_list.len()>0{
    pagebreak(weak:true)
    heading(numbering:none,[Abstract])
    if has(s("abstract")){s("abstract")}
    for (k,t) in ap{if has(s(k)){block([#strong(t+":") #s(k)])}}
    if part=="preview"{for (k,t) in excluded{if has(s(k)){block([#strong(t+":") #s(k)])}}}
    else if excluded.any(x=>has(s(x.first()))){block([Other abstract headings are not part of this article type; they are retained in the complete proof.])}
    if has(s("abstract-practice-implications")){block([*Practice Implications:* #s("abstract-practice-implications")])}
    if has(g("abstract_word_count")){block([Abstract word count: #g("abstract_word_count")])}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  if has(s("body")) or has(s("practice-implications")){pagebreak(weak:true);title-line()}
  source-art({manuscript-body();s("tables");s("figures")},main:true)
  sec("theoretical-analysis",[Theoretical Analysis/Presentation])
  sec("theoretical-implications",[Theoretical Implications])
  sec("practice-implications",[Practice Implications])
  source-art(render-appendix(),main:true)
  bib([References],12pt,15.6pt)
  context if (query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends"))){
    pagebreak(weak:true)
    heading(numbering:none,[Figure captions])
    separate-art(image,legends:true)
    s("figure-legends")
  }
  if part=="preview"{separate-art(image,tail:true)}
  separate-art(table,tail:true)
  if part=="preview"{
    sec("supplementary",[Supplementary material])
    if not meta.is_blind{sec("cover-letter",[Cover letter])}
  }else{
    if has(s("supplementary")){block([See supplemental digital content (supplied separately).])}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
}
