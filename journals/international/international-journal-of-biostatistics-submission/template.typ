#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let is-form=mode=="declarations"
  let proof=g("layout",d:"manuscript")=="typeset" and not is-form
  let base=if proof{9.5pt}else{if is-form{11pt}else{12pt}}
  let lead=if proof{3.5pt}else{if is-form{2.0pt}else{8.7pt}}
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(width:if proof{155mm}else{210mm},height:if proof{230mm}else{297mm},margin:if proof{(inside:18mm,outside:21mm,top:21mm,bottom:26mm)}else{25mm},numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:base,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:proof)
  set heading(numbering:(..n)=>if n.pos().len()<=4{numbering("1.1",..n)}else{none})
  show heading:set text(size:base,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:12pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(size:if proof{12pt}else{14pt})
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:if proof{8pt}else{11pt})
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(align:left+top,inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show raw.where(block:true):set block(above:7pt,below:7pt)
  show footnote.entry:e=>context if not query(<ijb-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<ijb-source-note>).any(m=>m.value==e.note.location()){e}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("ijb-table-symbol")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let n=tc.get().first() - 1
          let mark=numbering("a",n+1)
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<ijb-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<ijb-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,text(size:10pt,[#super(e.mark) #e.body]))
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:3pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let head(t,v)=if has(v){heading(numbering:none,t);v}
  let title()=block(above:0pt,below:10pt,text(size:if proof{17pt}else{16pt},weight:"bold",meta.title))
  let ident()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block([#strong(a.name)#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}])
      for v in (units(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("note",default:"")){
        if has(v){block(v)}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    s("title-note");s("author-note");s("present-address")
  }
  let decls=(("Acknowledgments","acknowledgements"),("Research ethics","ethics"),("Informed consent","consent"),("Author contributions","author-contributions"),("Use of Large Language Models, AI and Machine Learning Tools","ai-declaration"),("Conflict of interest","competing-interests"),("Research funding","funding"),("Data availability","data-availability"),("Consultant or advisory role","consultant-role"),("Role of sponsor","sponsor-role"),("Employment or leadership","employment"),("Honorarium","honorarium"),("Patents","patents"),("Other remuneration","remuneration"),("Software availability","software-availability"),("Trial registration","registration"))
  let value(k)={
    if k=="author-contributions" and named{(s(k),s("credit")).filter(has).join([#parbreak()])}
    else if k=="competing-interests"{if has(safe(k)){safe(k)}else{safe("conflicts")}}
    else if k in ("acknowledgements","funding","consultant-role","sponsor-role","employment","honorarium","patents","remuneration"){if named{s(k)}else{none}}
    else{safe(k)}
  }
  let declarations()={
    let rows=decls.enumerate().filter(e=>e.first() in range(1,8) or has(value(e.last().last())))
    if is-form{
      heading(numbering:none)[Ethical and Legal Declarations]
      table(columns:(.28fr,.72fr),stroke:.5pt,inset:6pt,table.header([*Statement*],[*Text*]),..rows.map(e=>(strong(e.last().first()),value(e.last().last()))).flatten())
    }else{for e in rows{heading(numbering:none,e.last().first());value(e.last().last())}}
  }
  let appendix()=if has(s("appendix")){
    let pieces=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:8pt,sticky:true,strong([Appendix #letter. #h.body]))
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let content()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let top(e)=e.func()==heading and e.at("depth",default:1)==1
    let tit(e)=if top(e){lower(number-text(e.body))}else{""}
    let start=nodes.position(e=>tit(e) in ("methods","materials and methods","methodology","method","patients and methods"))
    let end=if start==none{nodes.position(e=>tit(e) in ("results","discussion","results and discussion","conclusions","conclusion"))}else{let p=nodes.enumerate().find(((i,e))=>i>start and top(e));if p==none{none}else{p.first()}}
    let stop=if end==none{nodes.len()}else{end}
    let ethics()={if has(value("ethics")) or has(value("consent")){if start==none{heading[Methods]};head([Research ethics],value("ethics"));head([Informed consent],value("consent"))}}
    for (i,e) in nodes.enumerate(){if i==stop{ethics()};e}
    if stop==nodes.len(){ethics()}
    s("tables");s("figures")
  }
  let collect(doc,images:true,tables:true,source-only:false,tail:false)={
    show figure:f=>context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<ijb-art>])
      if not source-only{block(width:100%,above:6pt,below:6pt,align(center,if f.kind==table{[\[Place Table#if n!=none{[ #n]} near here\]]}else{[#f.supplement#if n!=none{[ #n]} supplied separately.]}))}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<ijb-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Table #if tail{[appears after the references.]}else{[supplied separately.]}]))}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<ijb-source-note>])}
        pdf.artifact(doc)
      }else{doc}
    }else{doc}
  }
  let art(kind,legends:false)=context{
    let items=query(<ijb-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if kind==table{
        if x.caption!=none or x.n!=none{block(width:100%,below:4pt,sticky:true,[*Table#if x.n!=none{[ #x.n]}.* #x.caption])}
        table-body(x.body)
      }else if legends{
        block([*Figure#if x.n!=none{[ #x.n]}.* #x.caption])
      }else{
        figure(x.body,kind:kind,caption:x.caption,numbering:if x.n==none{none}else{_=>x.n},alt:x.alt)
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:if proof{8pt}else{11pt},leading:3pt,entry-spacing:3pt)}else{s("bib_manual")}
  }
  let front-details()={
    if has(g("short_title")){block([*Running title:* #g("short_title")])}
      for (key,label) in (("word_count","Word count"),("figure_count","Figures"),("table_count","Tables"),("supplementary_material","Supplementary material")){if has(g(key)){block([*#label:* #g(key)])}}
  }
  if mode=="title"{title();ident();front-details();return}
  if mode=="declarations"{title();declarations();return}
  if mode=="response"{title();if named{head([Response to reviewers],s("reviewer-response"))};return}
  if mode=="cover"{title();if named{s("cover-letter");head([Suggested reviewers],s("reviewers"))};return}
  
  if mode=="supplement"{title();head([Supporting information],s("supplementary"));refs();return}
  if mode in ("tables","figures"){
    set footnote.entry(separator:none)
    heading(numbering:none,if mode=="tables"{[Tables]}else{[Figures]})
    collect({content();appendix()},images:mode=="figures",tables:mode=="tables",source-only:true)
    art(if mode=="tables"{table}else{image})
    return
  }
  title()
  ident()
  front-details()
  if has(s("abstract")){
    heading(numbering:none)[Abstract]
    if mode=="complete"{s("abstract")}else{
      show footnote:f=>context{[#pdf.artifact([#metadata(f.location())<ijb-source-note>]) (Abstract footnote not permitted; retained in complete manuscript.)]}
      show figure:f=>[ (Abstract figure or table not permitted; retained in complete manuscript.)]
      show table:t=>pdf.artifact([(Abstract table not permitted; retained in complete manuscript.)])
      show math.equation.where(block:true):e=>[(Abstract equation not permitted; retained in complete manuscript.)]
      s("abstract")
    }
  }
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  if mode=="complete"{content()}else{collect(content(),tail:true)}
  if mode!="complete"{
    if has(s("supplementary")){block([Supporting information is supplied separately.])}
    if named and (has(s("cover-letter")) or has(s("reviewers"))){block([Cover letter and suggested reviewers are supplied separately.])}
    if named and has(s("reviewer-response")){block([Response to reviewers is supplied separately.])}
    if decls.any(e=>has(value(e.last()))){block([Ethical and Legal Declarations are supplied separately.])}
  }
  if mode=="complete"{appendix();declarations()}else{collect(appendix(),tail:true)}
  refs()
  if mode!="complete"{
    context if query(<ijb-art>).any(x=>x.value.kind==table){pagebreak(weak:true);art(table)}
    context if query(<ijb-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figure legends];art(image,legends:true)}
  }
  if mode=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);head([Supporting information],s("supplementary"))}
    if named and (has(s("cover-letter")) or has(s("reviewers"))){pagebreak(weak:true);head([Cover letter],s("cover-letter"));head([Suggested reviewers],s("reviewers"))}
    if named and has(s("reviewer-response")){pagebreak(weak:true);head([Response to reviewers],s("reviewer-response"))}
  }
}
