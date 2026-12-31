#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": latin-serif
#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_declaration: meta.at("ai_declaration_blind", default: "")) } else { meta }
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",(),[])
  let selected-file=get("document_part",d:"main")
  let part=selected-file
  let blind=meta.is_blind
  let au=if blind{()}else{get("authors",d:())}
  let names=au.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name})
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  let has-cover=not blind and (au.len()>0 or part=="title-page" or has(slots.at("acknowledgements",default:none)) or has(get("funding_statement")))
  let abs=slots.at("abstract",default:none)
  let keys=get("keywords_list",d:())
  let ah=get("author_addresses").split("\n")
  let phones=get("author_telephones").split("\n")
  let note=get("funding_statement")

  let lead=15.6pt
  let band(s)=block(width:100%,above:9pt,below:lead,sticky:true,strong(s))
  let href(u,s)=link(u,s.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)))
  set document(title:meta.title,author:names)
  set page(width:210mm,height:279mm,margin:25.4mm,header:none,footer:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  let title()=block(width:100%,below:lead,sticky:true,strong(meta.title))
  let abstract-data()={
    if has(abs){band("Abstract");abs;parbreak()}
    if keys.len()>0{[#strong[Keywords:] #keys.join("; ")];parbreak()}
  }
  let comments=counter("author-comments")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>context {
    if not query(<cwe-comment>).any(x=>x.value.origin==e.note.location()){e}
  }
  let collect-note(n)=context {
    comments.step()
    context {
      let i=comments.get().first()
      [#metadata((index:i,body:n.body,origin:n.location())) <cwe-comment>#link(label("cwe-note-"+str(i)),super(str(i)))]
    }
  }
  if has-cover{
    title()
    let st=get("short_title")
    if has(st){[#strong[Suggested running head:] #st];parbreak()}
    let selected=au.position(a=>a.at("corresponding",default:false))
    for (i,a) in au.enumerate(){
      block(width:100%,below:lead,breakable:true,{
        strong(names.at(i))
        if i==selected{[ (corresponding author)]}
        for u in own(a){
          parbreak();if has(u.at("name_en",default:"")){u.name_en}else{u.name}
        }
        let da=ah.at(i,default:"")
        let ph=phones.at(i,default:"")
        let em=a.at("email",default:"")
        if has(da){parbreak();[Postal address: #da]}
        if has(em){parbreak();[Email: #href("mailto:"+em,em)]}
        if has(ph){parbreak();[Telephone: #ph]}
      })
    }
    abstract-data()
    let ack=slots.at("acknowledgements",default:none)
    if has(ack) or has(note){
      band("Acknowledgements")
      if has(ack){ack;parbreak()}
      if has(note){note;parbreak()}
    }
    if part=="preview"{pagebreak(weak:true)}
  }
  if part=="title-page" and not has-cover{title();abstract-data()}
  if part!="title-page"{
    set footnote(numbering:"1")
    if not has-cover or part=="preview"{title();abstract-data()}
    set heading(numbering:none)
    show heading:k=>block(width:100%,above:lead+6pt,below:lead,sticky:true,strong([#if k.numbering!=none{counter(heading).display(k.numbering);h(.5em)}#k.body]))
    show ref:r=>context {let e=r.element;if e!=none and e.func()==heading and e.numbering==none{link(e.location(),e.body)}else{r}}
    set figure(placement:none,gap:6pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:table):set block(breakable:true)
    show figure.caption:c=>block(sticky:c.kind == table,width:100%,strong([#if c.numbering!=none{[#c.supplement #c.counter.display(c.numbering). ]}#c.body]))
    set table(stroke:(x:none,y:.45pt),inset:(x:5pt,y:3pt))
    set math.equation(numbering:"(1)",number-align:right)
    let is-art(x)=(x.func()==figure and x.kind in (image,table)) or repr(x).starts-with("styled(child: context()")
    {
    show footnote:collect-note
    set par(first-line-indent:(amount:14.2pt,all:true))
    show heading:set par(first-line-indent:0pt)
    let rest=slots.body
    let nodes=if rest.has("children"){rest.children}else{(rest,)}
    for x in nodes{if not is-art(x){x}}
    }
    let rr=slots.at("bib_entries",default:())
    if slots.bibliography not in (none,[]){
      band("References")
      let extras=(:)
      for item in get("reference_originals").split("\n"){
        let line=item.split("|")
        if line.len()>1 and has(line.first()){extras.insert(line.first(),line.slice(1).join("|"))}
      }
      {set par(hanging-indent:.5in);slots.at("bib_manual", default: none)}
      if rr.len()>0{
        set par(hanging-indent:.5in)
        for e in rr{
          block(width:100%,breakable:true,above:lead,below:lead,{
            if e.target!=none{[#metadata(none)#label(e.target)]}
            e.body
            let tr=extras.at(e.key,default:"")
            if has(tr){linebreak();tr}
          })
        }
      }
    }
    context{
      let nn=query(<cwe-comment>)
      if nn.len()>0{
        band("Endnotes")
        for n in nn{
          let i=n.value.index
          [#block(width:100%,above:lead,below:lead,breakable:true,[#link(n.location(),super(str(i))) #n.value.body])#label("cwe-note-"+str(i))]
        }
      }
    }
    let rest=slots.body
    let tail=(if rest.has("children"){rest.children}else{(rest,)}).filter(is-art)
    if tail.len()>0{
      pagebreak(weak:true)
      for x in tail{
        counter(footnote).update(0)
        set footnote(numbering:"a")
        x
      }
    }
    if has(slots.at("appendix",default:none)){
      set par(first-line-indent:(amount:14.2pt,all:true))
      show heading:set par(first-line-indent:0pt)
      let app=slots.appendix
      for x in (if app.has("children"){app.children}else{(app,)}){
        if is-art(x){x}else{show footnote:collect-note;x}
      }
    }
    let dai=get("ai_declaration")
    if has(dai){band("Declaration on the Use of Artificial Intelligence");dai;parbreak()}
  }
}
