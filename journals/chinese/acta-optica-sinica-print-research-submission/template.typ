#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let cn=latin-serif+zh-serif
  let sans=zh-strong
  let get(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let records=meta.at("affiliations",default:())
  let named=records.filter(r=>not repr(r).starts-with("\""))
  let belongs(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(x=>x!="").dedup()
  let units=authors.map(belongs).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false)==true)
  let name-key(en)=if en{"name_en"}else{"name"}
  let n-stars(a)=if a in contacts{(("*",)*(contacts.position(b=>a==b)+1)).join()}else{""}
  let field(body,size:10.5pt,font:cn,weight:"regular",side:left,leading:4pt,sticky:false)=block(width:100%,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt,overhang:false)
    set align(side);set par(first-line-indent:0pt,spacing:0pt,leading:leading,justify:false)
    body
  })
  let centered(body,size:10.5pt,font:cn,weight:"regular",sticky:false)=field(body,size:size,font:font,weight:weight,side:center,sticky:sticky)
  let authors-and-units(en:false)={
    let visible=authors.filter(a=>a.at(name-key(en),default:"")!="")
    if visible.len()>0{
      centered(visible.map(a=>{
        let ids=if units.len()>1{belongs(a).map(u=>str(units.position(t=>t==u)+1)).join(",")}else{""}
        let m=ids+n-stars(a)
        [#a.at(name-key(en))#if m!=""{super(m)}]
      }).join(if en{[, ]}else{[，]}),size:10.5pt,font:if en{latin-serif}else{cn},sticky:true)
      v(4pt)
      for (i,u) in units.enumerate(){
        let reg=named.find(r=>r.name==u and r.at("name_en",default:"")!="")
        let alt=visible.map(a=>a.at("affiliation_list",default:())).flatten().find(v=>v.at("name",default:"")==u and v.at("name_en",default:"")!="")
        let line=if not en{u}else if reg!=none{reg.name_en}else if alt!=none{alt.name_en}else{""}
        if line!=""{centered([#if units.len()>1{super(str(i+1))}#line],size:9pt,font:if en{latin-serif}else{cn})}
      }
    }
  }
  let english-front()={
    if meta.at("title_en",default:"")!=""{centered(meta.title_en,size:14pt,font:latin-serif,weight:"bold",sticky:true);v(6pt)}
    authors-and-units(en:true)
  }
  let key-label(label)=text(font:sans,weight:"bold",label)
  let abstracts(en:false,long:false)={
    let a=if long{"long-abstract-en"}else if en{"abstract-en"}else{"abstract"}
    let label=if en{[Abstract]}else{[摘 要]}
    let key=if en{[Key words]}else{[关键词]}
    let words=if en{meta.keywords_en_list}else{meta.keywords_list}
    if a in slots{
      field([#key-label(label)#h(.75em)#slots.at(a)],size:9pt,font:if en{latin-serif}else{cn})
    }
    if words.len()>0{v(4pt);field([#key-label(key)#h(.75em)#words.join(if en{"; "}else{"；"})],size:9pt,font:if en{latin-serif}else{cn})}
  }
  let mails=contacts.filter(a=>a.at("email",default:"")!="")
  let wrap-mail(s)=if s.len()>42{s.clusters().chunks(12).map(x=>x.join("")).join(sym.zws)}else{s}
  let first-meta={
    if not blind and get("funding")!=""{field([基金项目：#meta.funding],size:9pt)}
    if mails.len()>0{
      field([通信作者：#mails.map(a=>[#n-stars(a) #link("mailto:"+a.email,wrap-mail(a.email))]).join([；])],size:9pt)
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let just-abstract=get("long_abstract_only")==true
  if just-abstract{
    set page(paper:"a4",margin:(x:31.75mm,y:25.4mm))
    english-front();v(6pt);abstracts(en:true,long:true)
  }else{context{
    let first-footer=context if here().page()==1{first-meta}
    let extra=calc.max(0pt,measure(first-meta,width:146.5mm).height - 26pt)
    set page(paper:"a4",margin:(x:31.75mm,top:25.4mm,bottom:25.4mm+extra),footer:first-footer,footer-descent:6mm)
    set text(font:cn,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt,overhang:false)
    set par(first-line-indent:2em,leading:5.5pt,spacing:5.5pt,justify:true)
    show regex("[!-~]{56,}"):it=>it.text.clusters().chunks(10).map(x=>x.join("")).join(sym.zws)
    centered(meta.title,size:18pt,weight:"bold",sticky:true);v(7pt)
    authors-and-units();v(7pt)
    abstracts()
    if get("classification")!="" or get("document_code")!=""{
      v(4pt);field([
        #if get("classification")!=""{[#key-label[中图分类号]#h(.45em)#get("classification")#h(1.4em)]}
        #if get("document_code")!=""{[#key-label[文献标志码]#h(.45em)#get("document_code")]}
      ],size:9pt)
    }
    if meta.at("title_en",default:"")!="" or "abstract-en" in slots or meta.keywords_en_list.len()>0{
      v(9pt);english-front();v(6pt);abstracts(en:true)
    }
    if slots.at("long-abstract-en", default:none) not in (none, [], [ ], "") {
      let lang = meta.at("lang", default:"zh-CN")
      let notice = if lang in ("zh-TW","zh-HK","zh-Hant") { [英文長摘要須另行提交。請在匯出設定開啟「僅匯出英文長摘要」產生檔案。] }
        else if meta.at("lang_code",default:"zh") == "zh" { [英文长摘要需另交。请在导出设置开启“仅导出英文长摘要”生成文件。] }
        else { [The extended English abstract is submitted separately. Turn on “Extended abstract only” in the export options to create it.] }
      block(width:100%,above:5pt,below:5pt,text(notice,size:9pt))
    }
    v(8pt)
    set heading(numbering:"1.1")
    show heading:set text(font:sans,size:10.5pt,weight:"bold")
    show heading.where(level:1):set text(size:16pt)
    show heading:set par(first-line-indent:0pt,leading:4pt)
    show heading:set block(sticky:true,above:9pt,below:5pt)
    set math.equation(numbering:n=>[（#n）],number-align:right,supplement:[式])
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(size:9pt)
    show figure.caption:set align(center)
    show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
    show figure.caption.where(position:top):set block(sticky:true)
    show figure.where(kind:image):set figure(supplement:[图])
    show figure.where(kind:table):set figure(supplement:[表])
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set block(above:8pt,below:8pt)
    show figure.where(kind:image):f=>{
      show block.where(above:.35em):b=>if f.caption!=none and b.body.func()!=align{
        let t=b.body.at("children",default:(b.body,)).first().at("text",default:"")
        if t.starts-with("("){b}else{context centered([Fig. #f.caption.counter.display(f.numbering) #b.body],size:9pt,font:latin-serif)}
      }else{b}
      f
    }
    show figure.where(kind:table):f=>context{
      let c=f.body.at("children",default:())
      let n=if f.caption!=none and f.numbering!=none{f.caption.counter.display(f.numbering)}else{[]}
      show table:t=>{
        let h=t.children.at(0,default:none)
        if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
          let count=h.children.len()
          let cont=table.cell(colspan:count,inset:0pt,context if here().page()>f.location().page(){centered([续表 #n],size:9pt);v(5pt,weak:false)})
          block(breakable:t.children.len()>count*8,table(columns:(1fr,)*count,align:t.align,
            table.header(cont,table.hline(stroke:.8pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.8pt)))
        }else{t}
      }
      block(breakable:true,above:7pt,below:7pt,if f.caption!=none and c.len()==2 and c.first().func()==table{
        f.caption
        {show align:_=>[];show block.where(above:.35em):b=>if b.body.func()!=align{
          block(sticky:true,width:100%,above:2pt,{set align(center);text(font:latin-serif,size:9pt)[Table #n #b.body]})
        };c.last()}
        v(3pt);c.first()
        {show block:b=>if b.body.func()==align{b};c.last()}
      }else{f})
    }
    set table(stroke:none,inset:(x:3pt,y:3pt))
    show table:set text(size:9pt)
    show table:set par(first-line-indent:0pt,leading:3pt)
    slots.body
    if not blind and "acknowledgements" in slots{v(6pt);field([#key-label[致谢]#h(.8em)#slots.acknowledgements])}
    if slots.bibliography!=none{
      v(5pt);field([参考文献],size:16pt,font:sans,weight:"bold",sticky:true)
      show block:b=>if b.body!=[]{[#linebreak()#b.body]}
      render-bib(slots.bibliography,size:9pt,leading:3.5pt,entry-spacing:2pt)
    }
    if "appendix" in slots{
      v(5pt);set heading(numbering:"A.1");counter(heading).update(0);slots.appendix
    }
    for (key,label,private) in (
      ("biography",[作者简介：],true),("supervisor-biography",[导师简介：],true),
      ("innovation",[创新点说明：],true),("aigc-statement",[人工智能生成内容（AIGC）辅助写作声明：],false),
    ){
      if key in slots and (not blind or not private){v(5pt);field([#key-label(label)#slots.at(key)],size:9pt)}
    }
  }}
}
