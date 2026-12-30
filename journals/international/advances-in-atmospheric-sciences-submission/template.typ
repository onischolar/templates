#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(x:1.25in,y:1in),numbering:"1",number-align:top+right)
  set par(first-line-indent:21.25pt,leading:15.6pt,spacing:15.6pt,justify:true)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:10pt) if g("line_numbers",d:true) and mode in ("manuscript","review-copy")
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  set footnote(numbering:"a")
  set heading(numbering:(..n)=>if n.pos().len()==1{str(n.pos().first())+"."}else{n.pos().map(str).join(".")})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:27.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"normal")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){
    block(width:100%,below:15.6pt,sticky:true,{set par(first-line-indent:0pt,leading:8.7pt);align(center,text(size:12pt,weight:"bold",t))})
  }
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let contacts=people.filter(a=>a.at("corresponding",default:false))
  let identity()=if named{
    if people.len()>0{
      block(width:100%,below:15.6pt,align(center,people.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a in contacts{super("*")}#if has(a.at("note",default:"")) or has(a.at("present_address",default:"")){footnote([#a.at("note",default:"")#if has(a.at("present_address",default:"")){[ Present address: #a.present_address]}])}
      ]).join(", ")))
      for (i,u) in orgs.enumerate(){block(width:100%,below:15.6pt,align(center,emph([#super(str(i+1)) #u])))}
      for a in contacts{block(width:100%,below:15.6pt,[*Corresponding author:* #a.name #if has(a.at("email",default:"")){[; #a.email]}])}
    }
    if present("author-note"){s("author-note")}
  }
  let front()={
    title()
    identity()
    if present("abstract"){block(width:100%,above:12pt,below:15.6pt,align(center,strong([ABSTRACT])));s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([*Key words:* #meta.keywords_list.join(", ")])}
    section("Article Highlights","highlights")
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:21.25pt)}
    else{s("bib_manual")}
  }
  let appendix(material)={
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      for c in (figure.where(kind:table),figure.where(kind:image),math.equation){counter(c).update(0)}
      {
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:27.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[: #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let capture(body,source-only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
      let t=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((n:n,t:t,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{[]}else{p.footnotes}))<aas-caption>])
      if not source-only{f}
    }
    if source-only{
      show text:none
      show raw:none
      show quote:q=>q.body
      show line:none
      show heading:none
      show ref:none
      show link:none
      show math.equation:none
      show table:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<aas-source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      show pagebreak:none
      pdf.artifact(body)
    }else{body}
  }
  let captions()=context{
    let rows=query(<aas-caption>).map(m=>m.value).filter(r=>r.n!=none and has(r.t))
    if rows.len()>0 or present("figure-legends"){
      if mode!="legends"{pagebreak(weak:true)}
      heading(numbering:none)[Figure captions]
      for r in rows{
        block(width:100%,above:15.6pt,below:15.6pt,[*Fig. #r.n.* #r.t])
        if has(r.translated){block(r.translated)}
        if has(r.note){block(r.note)}
        if has(r.footnotes){r.footnotes}
      }
      if present("figure-legends"){s("figure-legends")}
    }
  }
  show footnote.entry:e=>context{if not query(<aas-source-footnote>).any(x=>x.value==e.note.location()){e}}
  let research-body()={
    let body=s("body")
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    if not present(key){body;return}
    let nodes=if body!=none and body.has("children"){body.children}else{(body,)}
    let hlevel(h)=h.at("depth",default:h.at("level",default:1))
    let i=nodes.position(x=>x!=none and x.func()==heading and {let title=lower(number-text(x.body));title.contains("method") or title.contains("experimental procedure") or title.contains("research design")})
    if i==none{body;section("AI disclosure",key)}
    else{
      let depth=hlevel(nodes.at(i))
      let boundary=range(i+1,nodes.len()).find(j=>nodes.at(j)!=none and nodes.at(j).func()==heading and hlevel(nodes.at(j))<=depth)
      let end=if boundary==none{nodes.len()}else{boundary}
      nodes.slice(0,end).join()
      block(width:100%,sticky:true,strong([AI disclosure]))
      s(key);parbreak()
      nodes.slice(end).join()
    }
  }
  let all-art()={research-body();s("figures");s("tables");appendix(s("appendix"))}
  let declarations()={
    if named{section("Data availability","data-availability");section("Authors’ contributions","author-contributions");section("Competing interests","conflicts")}
    else{section("Data availability","data-availability-blind");section("Competing interests","conflicts-blind")}
    if named and (present("acknowledgements") or present("funding")){
      heading(numbering:none)[Acknowledgements]
      for k in ("acknowledgements","funding"){if present(k){s(k);parbreak()}}
    }

  }
  let supplement()={
    for c in (figure.where(kind:table),figure.where(kind:image),math.equation){counter(c).update(0)}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplement")
  }
  if mode=="title"{title();identity()}
  else if mode=="legends"{capture(all-art(),source-only:true);captions()}
  else if mode=="supplement"{
    title(t:[Electronic supplementary material]);title();identity();supplement();refs()
  }
  else{
    front()
    counter(heading).update(0)
    capture(all-art())
    declarations()
    refs()
    if present("figure-legends"){section("Figure captions","figure-legends")}
    if present("supplement"){
      if mode=="review-copy"{pagebreak(weak:true);heading(numbering:none)[Electronic supplementary material];supplement()}
      else{block(width:100%,above:15.6pt,text(style:"italic",[Electronic supplementary material is submitted separately.]))}
    }
  }
}
