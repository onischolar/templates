
#import "/__oni__/prelude.typ": latin-serif, zh-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in ("",none,[],())
  let part=get("document_part",d:"preview")
  let blind=get("is_blind")==true or part=="main"
  let au=if blind{()}else{get("authors",d:())}
  let names=au.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name})
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  let lead=15.6pt
  let band(s)=block(width:100%,above:lead,below:lead,sticky:true,strong(s))
  let headline()=block(width:100%,below:lead,sticky:true,strong(upper(meta.title)))
  let cover=not blind and au.len()>0
  set document(title:meta.title,author:names)
  set page(paper:"us-letter",margin:25.4mm,header:none,footer:none)
  set text(font:latin-serif+zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry: e=>{}
  if cover or part=="title"{
    headline()
    let addresses=get("author_postal_addresses").split("\n")
    let phones=get("author_telephones").split("\n")
    for (i,a) in au.enumerate(){
      band(names.at(i))
      for u in own(a){
        if has(u.at("name_en",default:"")){u.name_en}else{u.name}
        parbreak()
      }
      let ad=addresses.at(i,default:"")
      let ph=phones.at(i,default:"")
      let em=a.at("email",default:"")
      if has(ad){ad;parbreak()}
      if has(em){link("mailto:"+em,em.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)));parbreak()}
      if has(ph){ph;parbreak()}
    }
    if has(get("funding_statement")){band("Funding information");get("funding_statement");parbreak()}
    if has(slots.at("acknowledgements",default:none)){band("Acknowledgments");slots.acknowledgements;parbreak()}
    if part!="title"{pagebreak(weak:true)}
  }
  if part!="title"{
    counter(page).update(1)
    set page(footer:context align(center,str(counter(page).get().first())))
    headline()
    let en=slots.at("abstract",default:none)
    let ke=get("keywords_list",d:())
    if has(en){band("Abstract");en;parbreak()}
    if ke.len()>0{[#strong[Keywords:] #ke.join("; ")];parbreak()}
    let fr=get("french_abstract")
    let kf=get("keywords_fr")
    if has(fr) or has(kf){
      set text(lang:"fr")
      if has(fr){band("Résumé");fr;parbreak()}
      if has(kf){[#strong[Mots-clés :] #kf];parbreak()}
    }
    set heading(numbering:"1.1")
    show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
    show heading:k=>context{
      let n=if k.numbering==none{[]}else{[#counter(heading).display(k.numbering) #h(.45em)]}
      let hd=if k.level==1{strong(k.body)}else{emph(k.body)}
      if k.level >= 4{[#n#hd #h(.5em)]}
      else{block(width:100%,above:lead+6pt,below:lead,sticky:true,[#n#hd])}
    }
    show quote.where(block:true):set par(first-line-indent:0pt)
    show quote.where(block:true):q=>block(width:100%,inset:(left:15pt),above:lead,below:lead,{q.body;if q.attribution!=none{parbreak();align(right,q.attribution)}})
    set math.equation(numbering:"(1)",number-align:right)
    set figure(placement:none,gap:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:table):set block(breakable:true)
    show figure.caption:set par(first-line-indent:0pt)
    show figure.caption:c=>block(sticky:c.kind == table,width:100%,[#if c.numbering!=none{[#c.supplement #c.counter.display(c.numbering). ]}#c.body])
    show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
    set table(stroke:(x:none,y:.45pt),inset:(x:6pt,y:4pt))
    let notes=counter("babel-endnote")
    show footnote:n=>context{
        notes.step()
        context{
          let i=notes.get().first()
          [#metadata((index:i,body:n.body)) <babel-note>#link(label("babel-note-"+str(i)),super(str(i)))]
        }
      }
    {
    set par(first-line-indent:(amount:.5in,all:true))
    let body=slots.body
    let nodes=if body.has("children"){body.children}else{(body,)}
    let run=false
    for node in nodes{
      if run and node.func()==parbreak{run=false}
      else{
        node
        run=node.func()==heading and node.depth >= 4
      }
    }
    }
    context{
      let nn=query(<babel-note>)
      if nn.len()>0{
        band("Notes")
        for n in nn{
          let i=n.value.index
          [#block(width:100%,above:lead,below:lead,breakable:true,[#link(n.location(),str(i)+".") #n.value.body])#label("babel-note-"+str(i))]
        }
      }
    }
    let rr=slots.at("bib_entries",default:())
    if rr.len()>0 or has(slots.at("bibliography",default:none)){
      band("References")
      slots.at("bib_manual", default: none)
      if rr.len()>0{oni-bib-default(mode:"hanging",entries:rr,hanging-indent:24pt,leading:lead,entry-spacing:lead)}
    }
    if has(slots.at("appendix",default:none)){band("Appendix");{set par(first-line-indent:(amount:.5in,all:true));slots.appendix};parbreak()}
  }
}
