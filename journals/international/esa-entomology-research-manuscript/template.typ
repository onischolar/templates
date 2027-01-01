#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","ethics-statement","ai-disclosure"){k+"-blind"}else{k},default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"main")
  let jis=g("journal_profile",d:"standard")=="double-anonymous"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:meta.title,author:if mode in ("main","preview","title-page","cover-letter"){authors.map(a=>a.name)}else{()})
  set page(paper:"us-letter",margin:25.4mm,numbering:"1",number-align:right+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true) and mode in ("main","preview")
  show selector(figure).or(raw).or(footnote.entry):set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set table(stroke:(_,y)=>if y==0{(top:.9pt,bottom:.5pt)},align:left+top,inset:4pt)
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  let sec(k,label)=if has(s(k)){heading(numbering:none,outlined:false,level:1,label);s(k)}
  let title()=if has(meta.title){block(width:100%,above:12pt,below:12pt,strong(meta.title))}
  let identity()=if named{
    grid(columns:(1fr,1fr),column-gutter:12pt,
      {if has(g("running_title")){g("running_title");parbreak()};if has(g("section_name")){g("section_name")}},
      {set par(leading:2pt,spacing:2pt)
       for a in contacts{block(a.name);for u in units(a){block(u)};if has(a.at("address",default:"")) and a.address not in units(a){block(a.address)};if has(a.at("email",default:"")){block([E-mail: #a.email])}}
       if has(g("correspondence")){block(g("correspondence"))}
       if has(g("telephone")){block([Phone: #g("telephone")])}
       if has(g("fax")){block([Fax: #g("fax")])}
       s("contact-details")
      })
  }
  let names()=if named{
    if authors.len()>0{block(width:100%,below:12pt,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join(", "))}
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
    for a in authors{
      if has(a.at("address",default:"")) and a.address not in units(a){block([#a.name: #a.address])}
      if has(a.at("email",default:"")) and a not in contacts{block([#a.name: #a.email])}
      if has(a.at("orcid",default:"")){block([#a.name — ORCID #a.orcid])}
      if has(a.at("present_address",default:"")){block([#a.name — Present address: #a.present_address])}
      if has(a.at("note",default:"")){block([#a.name — #a.note])}
    }
  }
  let author-front()={identity();title();names()}
  let keywords()=if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  let abstracts()={
    sec("abstract",[Abstract])
    sec("abstract-translated",if has(g("translated_abstract_label")){g("translated_abstract_label")}else{[Abstract (second language)]})
    keywords()
  }
  let author-statements()=if named{
    sec("acknowledgements",[Acknowledgments])
    sec("author-contributions",[Author contributions])
    heading(numbering:none)[Funding]
    if has(s("funding")){s("funding")}else if g("no_funding",d:false){[None declared.]}
    heading(numbering:none)[Conflicts of Interest]
    if has(s("competing-interests")){s("competing-interests")}else if g("no_conflicts",d:false){[None declared.]}
  }
  let title-page()={author-front();if jis{keywords();author-statements()}else{abstracts()}}
  let refs-list()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References Cited]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:12pt)}
    else{s("bib_manual")}
  }
  let source-art(content, inline-cues:false, scope:"main") = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((scope:scope,kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes,alt:f.at("alt",default:none)))<export-art>])
        if inline-cues{
          if f.kind==table{block(width:100%,emph([Table #n follows the references.]))}
          else{block(width:100%,emph([See Figure #n legend after the references.]))}
        }
      }
    }
    show table:t=>{
      pdf.artifact({
        [#metadata((scope:scope,kind:table,n:none,supplement:[Tab.],body:t,title:none,note:none,translated:none,footnotes:[],alt:none))<export-art>]
        if inline-cues{[Unnumbered table follows the references.]}
      })
    }
    if inline-cues{content}else{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      show footnote.entry: _=>none
      content
    }
  }
  let meaningful-alt(c,title)={
    let walk(v)=if v==none{()}else{
      let a=v.at("alt",default:none)
      let own=if a not in (none,"",[],[ ]){(a,)}else{()}
      own+v.at("children",default:()).map(walk).flatten()+walk(v.at("body",default:none))+walk(v.at("child",default:none))
    }
    walk(c).filter(v=>v!=title and v!=title.at("text",default:"")).dedup()
  }
  let alt-line(x)={
    let valid=x.alt not in (none,"",[],[ ]) and x.alt!=x.title and x.alt!=(if x.title==none{""}else{x.title.at("text",default:"")})
    let alts=if valid{(x.alt,)}else{meaningful-alt(x.body,if x.title==none{[]}else{x.title})}
    block(width:100%,above:4pt,align(left,[*Alt text:* #if alts.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{alts.join("; ")}]))
  }
  let caption(x)=if x.n!=none or x.title!=none{block(width:100%,sticky:true,[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}])}
  let table-body(body,note:none)=context{
    let start=here()
    counter("esa-table-note").update(0)
    {show footnote:f=>{
      counter("esa-table-note").step()
      context{let mark=numbering("a",counter("esa-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<esa-table-note>]}
    }
    body}
    if note!=none{block(note)}
    context {
      for n in query(selector(<esa-table-note>).after(start).before(here())){
        block(width:100%,[#super(n.value.mark) #n.value.body])
      }
    }
  }
  show footnote.entry:f=>context if not query(<export-hidden-note>).any(n=>n.value==f.note.location()) and not query(<esa-table-note>).any(n=>n.value.loc==f.note.location()){f}
  let artwork(kind,legends:false)=context{
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.scope=="main" and x.kind==kind)
    for (i,x) in items.enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if kind==table{caption(x);if x.translated!=none{x.translated};table-body(x.body,note:x.note)}
      else{
        if not legends{align(center,x.body)}
        caption(x)
        alt-line(x)
        if x.translated!=none{x.translated}
        if x.note!=none{x.note}
      }
      x.footnotes
    }
  }
  let appendix-main()=if has(s("appendix")){
    let doc=s("appendix")
    let pieces=doc.at("children",default:(doc,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
      }
    }
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    sec("supplementary",[Supplementary material])
  }
  let collect(cues:false)=source-art({s("body");s("tables");s("figures");appendix-main()},inline-cues:cues)
  if mode=="title-page"{title-page();return}
  if mode=="cover-letter"{author-front();if named{sec("cover-letter",[Cover letter])};return}
  if mode=="graphical-abstract"{set page(width:171mm,height:auto,margin:0pt,numbering:none);show figure.where(kind:image):set figure(numbering:none);s("graphical-abstract");return}
  if mode=="supplement"{supplement();refs-list();return}
  if mode in ("tables","figures","legends"){
    set footnote.entry(separator:none)
    collect()
    artwork(if mode=="tables"{table}else{image},legends:mode=="legends")
    if mode=="legends"{sec("figure-legends",[Additional figure legends])}
    return
  }
  if jis and mode=="preview" and named{title-page();pagebreak(weak:true);title()}
  else{author-front()}
  abstracts()
  collect(cues:true)
  if mode=="main" and has(s("supplementary")){source-art(supplement(),scope:"supplement")}
  sec("nomenclatural-statement",[Nomenclatural statement])
  sec("ethics-statement",[Ethics statement])
  sec("data-availability",[Data availability])
  if not jis{author-statements()}
  else if mode=="main" and named and (("acknowledgements","funding","competing-interests","author-contributions").any(k=>has(s(k))) or g("no_funding",d:false) or g("no_conflicts",d:false)){block(width:100%,[Author declarations are supplied on the separate title page.])}
  sec("ai-disclosure",[Declaration of AI assistance])
  refs-list()
  context if query(<export-art>).any(m=>m.value.scope=="main" and m.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figure legends];artwork(image,legends:mode=="main")}
  sec("figure-legends",[Additional figure legends])
  context if query(<export-art>).any(m=>m.value.scope=="main" and m.value.kind==table){pagebreak(weak:true);heading(numbering:none)[Tables];artwork(table)}
  if mode=="preview"{
    if has(s("supplementary")){pagebreak(weak:true);supplement()}
    if has(s("graphical-abstract")){pagebreak(weak:true);{show figure.where(kind:image):set figure(numbering:none);sec("graphical-abstract",[Graphical abstract])}}
    if named and has(s("cover-letter")){pagebreak(weak:true);sec("cover-letter",[Cover letter])}
  }else{
    if has(s("supplementary")){block(width:100%,[Supplementary material is supplied separately.])}
    if has(s("graphical-abstract")){block(width:100%,[Graphical abstract is supplied separately.])}
    if named and has(s("cover-letter")){block(width:100%,[Cover letter is supplied separately.])}
  }
}
