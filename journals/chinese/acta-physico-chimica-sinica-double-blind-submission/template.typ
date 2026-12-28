
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:), slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let en=not meta.is_cjk
  let ft=if en{latin-serif}else{zh-serif}
  let people=if meta.is_blind{()}else{meta.authors}
  let part=get("output_part")
  let ztitle=if en{get("title_zh")}else{meta.title}
  let etitle=if en{meta.title}else{get("title_en")}
  let labels=(references:if en{[References]}else{[参考文献]},figure:if en{[Fig.]}else{[图]}, table:if en{[Table]}else{[表]},thanks:if en{[Acknowledgements]}else{[致谢]})
  let registry=meta.at("affiliations",default:()).filter(x=>not repr(x).starts-with("\"")).map(x=>x.name)
  let units-of(x)={
    if x==""{()}else if x in registry{(x,)}else{
      let prefix=registry.sorted(key:n=>-n.len()).find(n=>x.starts-with(n+", "))
      if prefix==none{x.split(regex("[;；]")).filter(n=>n!="")}else{(prefix,)+units-of(x.slice(prefix.len()+2))}
    }
  }
  let enunits=get("affiliations_en").split(regex("[;；]")).filter(a=>a!="")
  let units=people.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup()).flatten().dedup()
  let email-name=get("corresponding").split(regex("[;；]"))
  let para-gap=9pt
  let mid(it,font:ft,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:para-gap,spacing:para-gap)
    text(font:font,weight:if bold{"bold"}else{"regular"},it)
  }))
  let labeled(key,it,font:ft)=block(width:100%,{
    set text(font:font)
    set par(first-line-indent:0pt)
    [#strong(key) #it]
  })
  let author-panel(english:false)={
    let ou=if english {
      units.enumerate().map(((i,u))=>{
        let translated=people.map(a=>a.at("affiliation_list",default:())
          .filter(x=>x.name==u).map(x=>x.at("name_en",default:""))
          .find(x=>x!="")).find(x=>x not in (none,""))
        if translated==none {enunits.at(i,default:"")} else {translated}
      })
    } else {units}
    let keys=if english{people.filter(a=>a.at("name_en",default:"")!="")}else{people}
    if keys.len()>0{
      mid(keys.map(a=>{
        let no=a.at("affiliation_list",default:()).map(u=>u.name)
          .filter(u=>u!="" and u in units).dedup()
          .map(u=>units.position(k=>k==u))
          .filter(i=>ou.at(i,default:"")!="").map(i=>str(i+1))
        let marked=a.name in email-name
        [#if english{a.name_en}else{a.name}#if no.len()>0 or marked{super(no.join(",")+(if marked{"*"}else{""}))}]
      }).join(", "),font:if english{latin-serif}else{ft})
    }
    let lines=ou.enumerate().filter(((i,u))=>u!="")
    if lines.len()>0 {
      mid(lines.map(((i,u))=>[#super(str(i+1))#u]).join([； ]),
        font:if english{latin-serif}else{ft})
    }
  }
  set page(paper:"a4",margin:(x:20mm,y:25.4mm))
  set document(title:meta.title,author:people.map(a=>a.name))
  set text(font:ft,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:para-gap,spacing:para-gap)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold")
  show heading:set block(above:10pt,below:7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set figure(supplement:labels.figure)
  show figure.where(kind:table):set figure(supplement:labels.table)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(e=>e.func()==table.hline){
      block(breakable:true,table(columns:t.columns,align:t.align,inset:(x:4pt,y:4pt),stroke:none,
        table.header(table.hline(stroke:.9pt),..h.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:.9pt)))
    }else{t}
  }
  let title(content,font:ft)=if content!=""{mid(content,font:font,bold:true)}
  let private-info=if meta.is_blind{()}else{(
    (if en{[Correspondence:]}else{[通讯作者：]},get("correspondence")),
    ([基金项目：],get("funding")),([Funding:],get("funding_en"))
  ).filter(x=>x.at(1)!="")}
  let titles(attrs:false)={
    let ordered=if en{((etitle,latin-serif,true),(ztitle,zh-serif,false))}else{((ztitle,zh-serif,false),(etitle,latin-serif,true))}
    for (t,f,b) in ordered {
      title(t,font:f)
      if attrs{author-panel(english:b)}
    }
  }
  if part=="author"{
    titles(attrs:not meta.is_blind)
    if not meta.is_blind{
      for (k,v) in private-info{labeled(k,v)}
      if s("author-contributions")!=[]{labeled([Author Contributions:],s("author-contributions"))}
    }
  }else{
    if part=="supporting"{mid([Supporting Information],bold:true);titles(attrs:people.len()>0)}
    else{titles(attrs:people.len()>0)}
    if private-info.len()>0 and part!="supporting"{
      footnote(numbering:_=>[],{
        for (k,v) in private-info{labeled(k,v)}
      })
      counter(footnote).update(0)
    }
    if part!="supporting"{
      let zk=meta.at("keywords_list",default:())
      let ek=meta.at("keywords_en_list",default:())
      if en{
        if s("abstract")!=[]{labeled([Abstract:],s("abstract"),font:latin-serif)}
        if zk.len()>0{labeled([Keywords:],zk.join("; "),font:latin-serif)}
        if s("abstract-zh")!=[]{labeled([摘要：],s("abstract-zh"),font:zh-serif)}
        if get("keywords_zh")!=""{labeled([关键词：],get("keywords_zh"),font:zh-serif)}
        if s("abstract-en")!=[]{labeled([Abstract:],s("abstract-en"),font:latin-serif)}
      }else{
        if s("abstract")!=[]{labeled([摘要：],s("abstract"),font:zh-serif)}
        else if s("abstract-zh")!=[]{labeled([摘要：],s("abstract-zh"),font:zh-serif)}
        if s("abstract")!=[] and s("abstract-zh")!=[]{
          labeled([摘要栏说明：],[中文稿请将「中文摘要」栏的内容合并到「摘要」栏；独立中文摘要栏用于英语稿。],font:zh-serif)
        }
        if zk.len()>0{labeled([关键词：],zk.join("；"),font:zh-serif)}
        if s("abstract-en")!=[]{labeled([Abstract:],s("abstract-en"),font:latin-serif)}
        if ek.len()>0{labeled([Keywords:],ek.join("; "),font:latin-serif)}
      }
    }
    slots.body
    let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { (if en{"Appendix "}else{"附录 "}) + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:if en{[Section]}else{[节]})
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:if en{[Equation]}else{[式]})
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none,if en{[Appendix]}else{[附录]})}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }

  if s("appendix")not in (none,[],[ ]){render-appendix(s("appendix"))}
    if not meta.is_blind{
      if s("acknowledgements")!=[]{heading(numbering:none,labels.thanks);s("acknowledgements")}
      if s("author-contributions")!=[]{labeled([Author Contributions:],s("author-contributions"))}
    }
    if s("supporting-note")!=[]{labeled([Supporting Information:],s("supporting-note"))}
    if slots.bibliography not in (none,[],[ ]){
      heading(numbering:none,labels.references)
      {slots.at("bib_manual", default: none)}
      for e in slots.bib_entries{
        block(width:100%,breakable:true,{
          set par(first-line-indent:0pt,justify:false)
          if e.target!=none{[#metadata(none)#label(e.target)]}
          if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
        })
      }
    }
    if part!="supporting" and (s("toc-graphic")!=[] or s("toc-text")!=[] or s("graphical-abstract")!=[]){
      mid([TOC],bold:true)
      s("toc-text")
      s("toc-graphic")
      s("graphical-abstract")
    }
  }
}
