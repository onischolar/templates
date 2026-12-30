#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5pt,spacing:6pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:17pt,below:8pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:6pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table:set footnote(numbering:n=>("†","‡","§","¶").at(n - 1,default:str(n)))
  set footnote.entry(clearance:7pt,gap:3pt)
  show footnote.entry:e=>context{
    if not query(<palass-inline-note>).any(m=>m.value==e.note.location()){e}
  }
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:6pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:8pt,sticky:true,text(size:16pt,weight:"bold",t))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)={
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
  
      units.dedup()
    }
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>str(units.position(v=>v==u)+1)).join(",")
    let marks(n)=("†","‡","§","¶").at(n - 1,default:str(n))
    if people.len()>0{let names=people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote(numbering:marks,[Present address (#a.name): #a.present_address])}]).join([, ]);block(width:100%,align(left,[#names]))}
    for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
    for a in people{
      if has(a.at("address",default:"")) or has(a.at("email",default:"")) or has(a.at("orcid",default:"")) or has(a.at("note",default:"")) or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:""),a.at("note",default:"")){if has(v){linebreak();v}}])
      }
    }
    section("Contact details","contact-details")
  }
  let keywords()=if meta.keywords_list.len()>0{block([*Key words:* #meta.keywords_list.join(", ")])}
  let abstract()={
    section("Abstract","abstract")
    keywords()
  }
  let preliminary()={
    if named {
      if present("acknowledgements") or present("funding"){
        heading(numbering:none)[Acknowledgments]
        s("acknowledgements");s("funding")
      }
      section("Author contributions","author-contributions")
    }
  }
  let disclosure()={
    let keys=if named{("ai-declaration","ai-declaration-blind")}else{("ai-declaration-blind",)}
    let vals=keys.map(s).filter(has)
    if vals.len()>0{heading(numbering:none)[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process];for v in vals{v;parbreak()}}
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      {
        for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>numbering("A",i+1)+if n.pos().len()>1{"."+n.pos().slice(1).map(str).join(".")}else{""})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:8pt,sticky:true,strong([Appendix #numbering("A",i+1). #h.body]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let supp()={
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    {
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      section("Supporting information","supplementary")
    }
  }
  let inline-notes(body)={
    show footnote:f=>context{
      pdf.artifact([#metadata(f.location())<palass-inline-note>])
      h(.25em);[(#f.body)]
    }
    show table:t=>{show footnote:f=>f;t}
    body
  }
  let declarations()={
    let v=if named and present("data-availability"){s("data-availability")}else{s("data-availability-blind")}
    if has(v){heading(numbering:none)[Data availability statement];v;parbreak()}
    heading(numbering:none)[Conflict of interest]
    let c=if named and present("conflicts"){s("conflicts")}else{s("conflicts-blind")}
    if has(c){c}
    else if g("conflict_status")=="none"{[The authors declare no competing interests.]}
    for (k,b,h) in (("ethics","ethics-blind",[Ethics approval]),("consent","consent-blind",[Patient consent])){
      section(h,if named and present(k){k}else{b})
    }
    if named{section("Permission to reproduce material","permission");section("Clinical trial registration","trial-registration")}
    disclosure()
  }
  if mode=="title"{
    title()
    identity()
    if named{section("Funding","funding")}
    declarations()
  }else if mode=="supplement"{
    title(t:[Supporting information for #meta.title])
    identity()
    inline-notes(supp())
    refs()
  }else{
    title()
    identity()
    inline-notes(abstract())
    inline-notes({s("body");s("figures");s("tables")})
    preliminary()
    declarations()
    if present("supplementary") and mode!="review-copy"{notice("Supporting information is supplied separately.","支持资料另交。","支持資料另交。")}
    refs()
    inline-notes(appendix())
    if mode=="review-copy" and present("supplementary"){pagebreak(weak:true);inline-notes(supp())}
  }
}
