
#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",(),[])
  let blind=get("is_blind")==true
  let mode=if blind {"review"}else{get("export_part",d:"final")}
  let covered=mode=="cover" and not blind
  let hid=blind or mode=="review"
  let authors=if hid{()}else{get("authors",d:())}
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let pool=authors.map(own).flatten()
  let ids=pool.map(u=>u.name).dedup()
  let addr(k)={
    let u=pool.find(x=>x.name==k and has(x.at("name_en",default:"")))
    if u==none{k}else{u.name_en}
  }
  let nm(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let mail(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let field(k,i)=get(k).split("\n").at(i,default:"")
  let main-size=12pt
  let base=13.8pt
  set document(title:meta.title,author:authors.map(nm))
  set page(paper:"a4",margin:(x:1.25in,y:1in),header:none,footer:none)
  set text(font:latin-serif,size:main-size,top-edge:main-size,bottom-edge:0pt,lang:"en")
  set par(justify:true,first-line-indent:0pt,spacing:1.8pt,leading:1.8pt)
  let blue=rgb("#B8CCE4")
  let grey=rgb("#D9D9D9")
  let title()=block(width:100%,below:18.4pt,sticky:true,align(left,text(size:16pt,top-edge:16pt,weight:"bold",meta.title)))
  let label1(body,before:11.5pt,after:7pt)=block(width:100%,sticky:true,above:before,below:after,
    fill:blue,align(center,text(size:14pt,top-edge:14pt,weight:"bold",body)))
  set heading(numbering:none)
  show heading:h=>{
    if h.level==1 {label1(h.body,before:29.4pt,after:15.6pt)}
    else {
      block(width:100%,sticky:true,above:15.6pt,below:15.6pt,align(left,text(size:12pt,top-edge:12pt,weight:"bold",style:if h.level==2 {"normal"}else{"italic"},h.body)))
    }
  }
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption.where(kind:table): set text(size:11pt,top-edge:11pt)
  set table(stroke:.75pt,inset:(x:5pt,y:2pt))
  show table.cell: set text(size:11pt,top-edge:11pt)
  show table.header: set table.cell(fill:grey)
  let create-cover()={
    set par(justify:false,spacing:1.8pt,leading:1.8pt)
    title()
    block(width:100%,below:7pt,sticky:true,strong[Authors’ Biographical Note])
    if authors.len()>0 {
      for (i,a) in authors.enumerate() {
        let assoc=own(a).map(u=>u.name).dedup().map(addr).join("; ")
        let e=a.at("email",default:"")
        block(width:100%,breakable:false,below:7pt,stroke:(bottom:.6pt),table(columns:(24pt,47%,10pt,1fr),
          stroke:none,align:(center,left,center,left),inset:(x:4pt,y:2pt),
          table.cell(rowspan:7,str(i+1)),
          [Title],[:],a.at("professional_title",default:""),
          [Authorship Name],[:],nm(a),
          [Affiliation (Department/School and University/Institution)],[:],assoc,
          [City or State],[:],field("author_city",i),
          [Country],[:],field("author_country",i),
          [Email address],[:],if has(e){mail(e)}else{[]},
          [Shipping address],[:],field("author_shipping",i)))
      }
    }
  }
  if covered {
    create-cover()
  } else {
    if mode=="preview" and authors.len()>0 {
      create-cover()
      pagebreak(weak:true)
    }
    if mode=="final" {block(width:100%,below:base,fill:blue,align(right,strong[Research Paper]))}
    title()
    if mode=="final" and authors.len()>0 {
      block(width:100%,below:base,align(left,authors.map(a=>{
        let refs=own(a).map(u=>u.name).dedup().map(n=>str(ids.position(k=>k==n)+1))
        [#nm(a)#if refs.len()>0 {super(refs.join(","))}#if a.at("corresponding",default:false)==true {[\*]}]
      }).join(", ",last:", and ")))
      if ids.len()>0 {
        block(width:100%,below:base,align(left,ids.enumerate().map(((i,k))=>[#super(str(i+1))#h(3pt)#emph(addr(k))]).join(linebreak())))
      }
      let corr=authors.filter(a=>a.at("corresponding",default:false)==true and has(a.at("email",default:"")))
      if corr.len()>0 {
        block(width:100%,below:2*base,align(left,[\* Corresponding author: #corr.map(a=>mail(a.email)).join("; ")]))
      }
    }
    let kw=get("keywords_list",d:())
    if "abstract" in slots {
      label1([Abstract])
      block(width:100%,fill:grey,inset:(x:1.5pt,y:1pt),slots.abstract)
    }
    if kw.len()>0 {
      block(width:100%,above:base,pad(left:1in,right:1in,align(center,[*Keywords:* #emph(kw.join(", "))])))
    }
    if "abstract" in slots or kw.len()>0 {pagebreak(weak:true)}
    {
      set par(spacing:15.6pt)
      show table:set par(spacing:1.8pt)
      show figure.caption:set par(spacing:1.8pt)
      slots.body
    }
    if "appendix" in slots {slots.appendix}
    if not hid and mode=="final" and "acknowledgements" in slots {
      label1([Acknowledgements])
      slots.acknowledgements
    }
    if has(get("practical_implications")) {
      label1([Practical Implications for Asian Business])
      get("practical_implications")
    }
    let entries=slots.at("bib_entries",default:())
    if slots.bibliography not in (none,[]) {
      label1([References])
      set text(size:11pt,top-edge:11pt)
      render-bib(slots.at("bib_manual", default: none),leading:1.65pt,entry-spacing:12.65pt)
      if entries.len()>0 {oni-bib-default(mode:"plain",entries:entries,leading:1.65pt,entry-spacing:12.65pt)}
    }
  }
}
