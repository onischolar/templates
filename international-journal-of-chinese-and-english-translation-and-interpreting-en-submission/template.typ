#import "/__oni__/prelude.typ": latin-serif,latin-sans
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in ("",none,(),[])
  let part=get("output_part",d:"named")
  let blind=get("is_blind")==true or part=="anonymous"
  let authors=if blind{()}else{get("authors",d:())}
  let nm(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let own(a)=a.at("affiliation_list",default:()).filter(x=>has(x.name))
  let sr(v,n,w:"regular")=text(font:latin-serif,size:n,top-edge:n,bottom-edge:0pt,weight:w,v)
  let label(t)=block(width:100%,above:18pt,below:6pt,sticky:true,sr(t,14pt,w:"bold"))
  let showv(t,v)=if has(v){label(t);v;parbreak()}
  let href(u,s)=link(u,s.replace(regex("[@._+/-]"),m=>m.text+str(sym.zws)))
  let journal="International Journal of Chinese and English Translation & Interpreting"
  let home="https://ijceti.at-journals.com"
  let lead=4.14pt
  let body-indent=(amount:11.35pt,all:true)
  set document(title:meta.title,author:authors.map(nm))
  set text(font:latin-serif,size:11pt,top-edge:11pt,bottom-edge:0pt,lang:"en")
  set page(paper:"a4",margin:(x:72pt,top:77pt,bottom:85pt),
    header-ascent:15%,header:context{
      let i=counter(page).get().first()
      if part!="title" or blind{
        set text(font:latin-sans,size:11pt,top-edge:11pt,bottom-edge:0pt)
        set par.line(numbering:none)
        if i==1{
          grid(columns:(1fr,105pt),column-gutter:5pt,align:(top+left,top+right),emph(journal),href(home,home))
          v(3.3pt)
          line(length:100%,stroke:.75pt)
          v(12.7pt)
        }else{
          align(right,emph(journal))
          v(10pt)
          line(length:100%,stroke:.75pt)
        }
      }
    },
    footer-descent:21%,footer:context{
      let i=counter(page).get().first()
      if i>1 and (part!="title" or blind){align(right,sr(str(i),9pt))}
    })
  set par(justify:true,leading:lead,spacing:lead+6pt,first-line-indent:body-indent)
  let identity(a)={
    block(width:100%,above:18pt,below:6pt,sticky:true,sr(nm(a),12pt,w:"bold"))
    let low=content=>{
      block(width:100%,above:0pt,below:0pt,{
        set par(first-line-indent:0pt,justify:false,leading:1.55pt,spacing:1.55pt)
        sr(content,10pt)
      })
    }
    for u in own(a).dedup(key:u=>u.name){
      let k=u.at("name_en",default:"")
      low(if has(k){k}else{u.name})
    }
    let em=a.at("email",default:"")
    if has(em){low([Email: #href("mailto:"+em,em)])}
    let o=a.at("orcid",default:"")
    if has(o){
      let uri=if o.starts-with("https://orcid.org/"){o}else{"https://orcid.org/"+o}
      low([ORCID: #href(uri,uri)])
    }
  }
  let bios()={
    let rows=get("biographies").split("\n")
    let bs=authors.enumerate().map(((i,a))=>(a,a.at("bio",default:a.at("biography",default:rows.at(i,default:""))))).filter(x=>has(x.last()))
    if bs.len()>0{
      label("About the Authors:")
      for (a,b) in bs{[#strong(nm(a)) #b];parbreak()}
    }
  }
  if part=="title" and not blind{
    block(width:100%,below:12pt,sticky:true,sr(meta.title,18pt,w:"bold"))
    for a in authors{identity(a)}
    showv("Declarations and Acknowledgement:",get("named_disclosures"))
    bios()
  }else{
    set par.line(numbering:n=>text(font:latin-sans,size:11pt,str(n)),numbering-scope:"document",number-margin:left,number-clearance:8pt)
    show table:set par.line(numbering:none)
    show footnote.entry:set par.line(numbering:none)
    v(-8pt)
    block(width:100%,below:27pt,sticky:true,sr("RESEARCH ARTICLE",20pt))
    block(width:100%,below:18pt,sticky:true,sr(meta.title,18pt,w:"bold"))
    for a in authors{identity(a)}
    let ab=slots.at("abstract",default:none)
    if has(ab){
      block(width:100%,above:12pt,below:8pt,sticky:true,{
        set par(first-line-indent:0pt)
        line(length:100%,stroke:.45pt)
        v(9pt)
        align(center,sr("Abstract:",12pt,w:"bold"))
      })
      block(width:100%,inset:(left:28.35pt,right:40.25pt),{
        set par(leading:1.55pt,spacing:1.55pt,first-line-indent:0pt)
        sr(ab,10pt)
      })
    }
    let kw=get("keywords_list",d:())
    if kw.len()>0{
      block(width:100%,above:18pt,{set par(first-line-indent:0pt);strong([Keywords: #kw.join(", ")])})
    }
    set heading(numbering:"1.1")
    show heading:e=>{
      let l=e.level
      let size=if l==1{14pt}else if l==2{12pt}else{11pt}
      block(width:100%,above:if l==1{18pt}else{12pt},below:6pt,sticky:true,{
        set par(first-line-indent:0pt,justify:false)
        let num=if e.numbering!=none{numbering(if l==1{"1."}else{"1.1"},..counter(heading).get())}
        sr([#if num!=none{num;h(.40em)}#e.body],size,w:"bold")
      })
    }
    set figure(placement:none,gap:6pt)
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:[. ])
    show figure.caption:it=>align(center,sr(it,10pt,w:"bold"))
    set math.equation(numbering:"(1)",number-align:right)
    block(width:100%,inset:(left:2.85pt,right:0pt),breakable:true,slots.body)
    let ds=if blind{get("anonymous_disclosures")}else{get("named_disclosures")}
    let ak=if blind{none}else{slots.at("acknowledgements",default:none)}
    if has(ds) or has(ak){
      label("Declarations and Acknowledgement:")
      if has(ds){ds}
      if has(ak){ak}
    }
    let bs=slots.at("bib_entries",default:())
    if bs.len()>0 or has(slots.at("bibliography",default:none)){
      label("References")
      set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
      slots.at("bib_manual", default: none);oni-bib-default(mode:"hanging",entries:bs,hanging-indent:.5in,leading:2pt,entry-spacing:7pt)
    }
    if has(slots.at("appendix",default:none)){
      set heading(numbering:none)
      slots.appendix
    }
    if not blind{bios()}
  }
}
