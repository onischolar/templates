#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let corresponding=authors.find(a=>a.at("corresponding",default:false)==true)
  let cnmt=if corresponding!=none {corresponding.at("email",default:"")} else {""}
  let get(k) = meta.at(k, default: "")
  let authorval(a, k) = a.at(k, default: "")
  let units(a)=a.at("affiliation_list",default:())
  let institutions=authors.map(a=>units(a).map(u=>u.name)).flatten().dedup()
  let affiliation(a)=units(a).map(u=>institutions.position(x=>x==u.name)).filter(i=>i!=none).map(i=>str(i+1)).join(",")
  let people(en: false) = {
    let namekey=if en {"name_en"} else {"name"}
    let affkey=if en {"affiliation_en"} else {"affiliation"}
    let parts=authors.filter(a=>authorval(a,namekey)!="")
    if parts.len()>0 {
      align(center,text(size:11pt,parts.map(a => {
        let n=affiliation(a)
        let name=a.at(namekey)
        let author=[#name#super(if n!="" and institutions.len()>1 {n})]
        if name.clusters().len()<=32 {box(author)} else {author}
      }).join(if en {", "} else {"，"})))
      let addresses=institutions.enumerate().map(((i,inst))=>{
        let u=authors.map(a=>units(a)).flatten().find(u=>u.name==inst)
        let n=if en{let v=u.at("name_en",default:"");if v in (none,""){inst}else{v}}else{inst}
        if institutions.len()>1 {[#(i+1). #n]}else{n}
      }).filter(x=>x!=none)
      if addresses.len()>0 {align(center,text(size:8pt,[(#addresses.join(if en {"; "} else {"；"}))]))}
    }
  }
  let field(label,value) = block(above:3pt,below:3pt)[#strong(label)#value]
  let noindent(body) = {set par(first-line-indent:0pt);body}
  let abstract(style, value) = if value != none {
    block(above:5pt,below:3pt,breakable:true,noindent([#strong(style)#value]))
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set columns(gutter:56.65pt)
  let foot=if named and cnmt!="" {text(size:8pt)[通信作者：#corresponding.name，#link("mailto:"+cnmt,cnmt)]}
  let footer=context if counter(page).get().first()==1 and foot!=none {align(left,foot)}
  set page(paper:"a4",margin:(x:36pt,y:36pt),columns:2,numbering:none,footer:footer)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:3.5pt,spacing:3.5pt)
  set heading(numbering:"1.1.1")
  show heading: set par(first-line-indent:0pt)
  show heading: set block(sticky:true,above:7pt,below:4pt)
  show heading: set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:1): set text(size:12pt)
  show heading.where(level:1): x=>if x.body==[引言] or x.body==[Introduction] {
    counter(heading).update(0)
  }else{x}
  set math.equation(numbering:"(1)",supplement:[式],number-align:end)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:image): f=>{
    show figure.caption.where(position:bottom): c=>{
      show block.where(above:.35em): b=>if b.body.func()!=align {
        context text(size:9pt,lang:"en")[#if c.numbering!=none {[Fig.#c.counter.display(c.numbering) ]}#b.body];parbreak()
      }else{b}
      c
    }
    f
  }
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    let parts=if f.body.func()==[].func(){f.body.children}else{()}
    if f.caption!=none and parts.len()==2 and parts.first().func()==table {
      let n=context f.caption.counter.display(f.caption.numbering)
      let rendered=block(breakable:true,{
        f.caption
        // The standard figure contributes its translation and note separately.
        {show align: _=>[];show block: it=>if it.body.func()!=align {
          v(2pt);text(size:9pt,lang:"en")[Tab.#n #it.body];parbreak();v(2pt)
        };parts.last()}
        context {
          let unit=meta.at("table_units",default:(:)).at(str(f.caption.counter.get().first()),default:"")
          if unit!="" {align(right,text(size:9pt)[单位：#unit])}
        }
        parts.first()
        {show block: it=>if it.body.func()==align {it};parts.last()}
      })
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,rendered)}else{rendered}
    }else{f}
  }
  show figure.caption: set text(size:9pt,weight:"bold")
  show figure.caption: set par(first-line-indent:0pt,justify:false)
  set figure.caption(separator:h(.6em))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt)
  show table: set text(size:9pt)
  show figure.where(kind:"algorithm"): set figure(supplement:[算法])
  show figure.where(kind:"algorithm"): x => {
    show regex("^Algorithm"): [算法]
    x
  }
  let grouped-front = pad(x:20.7pt,{
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:4pt)
    let doi=get("article_doi")
    let cstr=get("article_cstr")
    if named and (doi!="" or cstr!="") {
      block(text(size:8pt,{
        if doi!="" {[DOI：#link("https://doi.org/"+doi,doi)　]}
        if cstr!="" {[CSTR：#cstr]}
      }))
    }
    align(center,block(above:14pt,below:8pt,sticky:true,text(size:20pt,weight:"regular",meta.title)))
    people()
    {
      set text(size:9pt)
      abstract([摘　要：],slots.at("abstract",default:none))
      if meta.keywords_list.len()>0 {field([关键词：],meta.keywords_list.join("；"))}
      let en=get("title_en")
      if en!="" {align(center,block(above:8pt,below:7pt,sticky:true,text(font:latin-serif,lang:"en",size:16pt,weight:"bold",en)))}
      people(en:true)
      if "abstract-en" in slots {set text(lang:"en");abstract([Abstract: ],slots.at("abstract-en"))}
      if meta.keywords_en_list.len()>0 {set text(lang:"en");field([Keywords: ],meta.keywords_en_list.join("; "))}
    }
  })
  context {
    let width=210mm-72pt
    if measure(block(width:width,grouped-front)).height < 440pt {
      place(top,scope:"parent",float:true,clearance:12pt,block(width:100%,grouped-front))
    } else {
      page(paper:"a4",margin:(x:36pt,y:36pt),columns:1,numbering:none,footer:footer,grouped-front)
    }
  }
  // This publisher prints square citation numbers on the baseline.
  {
    show super: it => {
      let pieces=if it.body.has("children") {it.body.children}else{(it.body,)}
      let value=pieces.map(k=>if k.has("text"){k.text}else{""}).join("")
      if value.starts-with("[") and value.ends-with("]"){it.body}else{it}
    }
    slots.body
  }
  if named and "acknowledgements" in slots {heading(numbering:none)[致谢];slots.acknowledgements}
  if (if meta.is_blind{"data-availability-blind"}else{"data-availability"}) in slots {heading(numbering:none)[数据可用性声明];slots.at((if meta.is_blind{"data-availability-blind"}else{"data-availability"}))}
  if slots.bibliography!=none {
    heading(numbering:none)[参考文献（References）]
    render-bib(slots.bibliography,size:9pt,leading:4pt,entry-spacing:5pt)
  }
  if named {
    let bios=authors.enumerate().filter(x=>x.first()==0 or x.last()==corresponding).map(x=>x.last())
      .filter(a=>authorval(a,"biography")!="")
    if bios.len()>0 {
      heading(numbering:none)[作者简介]
      noindent(for a in bios {block(text(size:9pt)[#strong(a.name) #a.biography])})
    }
  }
  if "appendix" in slots {
    heading(numbering:none)[附录]
    {counter(heading).update(0);set heading(numbering:"A.1");slots.appendix}
  }
  let submitted(it,title,heads,fields,slot) = {
    let supplied=slot in slots
    if supplied {heading(numbering:none,title);slots.at(slot)}
    if it.len()>0 {
      let cols=fields.len()
      let content=it.enumerate().map(((k,x))=>{
        (str(k+1),..fields.slice(1).map(field=>{
          let v=x.at(field,default:"")
          if v!="" and field in ("url","product_url"){link(v)}else{v}
        }))
      }).flatten()
      let rows = {
        set text(size:8.5pt)
        set par(first-line-indent:0pt,leading:2pt)
        table(columns:(1fr,) * cols,table.header(..heads.map(x=>strong(x))),..content)
      }
      if supplied {rows}
      else {place(bottom,scope:"parent",float:true,clearance:10pt,block(width:100%,breakable:false,{
        align(center,strong(title))
        rows
      }))}
    }
  }
  if named {
    submitted(meta.at("funding_items",default:()),[表 A.1　本文基金项目信息表],
      ([基金序号],[基金全称],[项目课题名],[项目号],[项目负责人],[起止时间]),
      ("index","funding_name","project","grant","person","period"),"funding-information")
    submitted(meta.at("preprints",default:()),[本文手稿的预印本发布情况],
      ([序号],[预印本平台],[本文预印本平台链接],[发布语种],[发布日期],[已向本刊投稿的声明]),
      ("index","platform","url","language","date","declared"),"preprint-information")
  }
  let products=meta.at("product_items",default:())
  if "product-information" in slots or products.len()>0 {
    heading(numbering:none)[表 B.1　本文产品及型号信息表]
    if "product-information" in slots {slots.at("product-information")}
    if products.len()>0 {
      let rows=products.map(x=>{
        let url=x.at("url",default:"")
        let model=x.at("model",default:"")
        ((if url!="" {link(url,model)}else{model}),
          x.at("brand",default:""),x.at("maker",default:""),x.at("country",default:""))
      }).flatten()
      table(columns:(1fr,1fr,1fr,1fr),table.header([产品型号],[生产商简称],[生产商全称],[生产商所属国家]),..rows)
    }
  }
}
