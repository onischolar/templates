#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let english=meta.lang_code=="en"
  let authors=if meta.is_blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(has).dedup()
  let unit-en(u)=all-units.find(a=>a.name==u and has(a.at("name_en",default:none)))
  let authors-row(en:false)=authors.map(a=>{
    let n=if en{a.at("name_en",default:none)}else{a.name}
    if en and english and not has(n){n=a.name}
    if not en and english and not has(a.at("name_en",default:none)){n=none}
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(v=>v==u)+1))
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(has).join(if en{", "}else{"，"})
  let units-row(en:false)=units.enumerate().map(((i,u))=>{
    let eu=unit-en(u)
    let name=if en{if eu!=none{eu.name_en}else if english{u}}else{if not english or eu!=none{u}}
    if has(name){[#if units.len()>1{str(i+1)+" "}#name]}
  }).filter(has).join(if en{"; "}else{"；"})
  let cn-title=if english{g("title_zh")}else{meta.title}
  let en-title=if english{meta.title}else{g("title_en")}
  let cn-abs=if english{s("abstract-zh")}else{(s("abstract"),s("abstract-zh")).filter(has).join([ ])}
  let en-abs=if english{(s("abstract"),s("abstract-en")).filter(has).join([ ])}else{s("abstract-en")}
  let cn-kw=if english{g("keywords_zh")}else{meta.keywords_list.join("；")}
  let en-kw=if english{meta.keywords_list.join("; ")}else{meta.keywords_en_list.join("; ")}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:55.3pt,y:61pt),columns:2,
    header:context{
      let pg=counter(page).get().first()
      set text(font:zh-serif,size:8pt)
      if pg==1{
        block(width:100%,{
          grid(columns:(1fr,2fr,1fr),align:(left,center,right),column-gutter:4pt,
            [#if has(g("volume")){[第#g("volume")卷 ]}#if has(g("issue")){[第#g("issue")期]}],
            [液晶与显示#linebreak()#text(font:latin-serif)[Chinese Journal of Liquid Crystals and Displays]],
            if has(g("publication_date")){g("publication_date")}else{[]})
          line(length:100%,stroke:0.5pt)
        })
      }else{
        let short=g("short_title")
        let head=if calc.rem(pg,2)==0 or not has(short){[液晶与显示]}else{
          if authors.len()>0{[#authors.first().name#if authors.len()>1{[，等]}：#short]}else{short}
        }
        block(width:100%,{
          grid(columns:(1fr,2fr,1fr),align:(left,center,right),
            if calc.rem(pg,2)==0{str(pg)}else{if has(g("issue")){[第#g("issue")期]}else{[]}},
            head,
            if calc.rem(pg,2)==1{str(pg)}else{if has(g("volume")){[第#g("volume")卷]}else{[]}})
          line(length:100%,stroke:0.5pt)
        })
      }
    },header-ascent:9pt)
  set columns(gutter:11.8pt)
  set text(font:if english{latin-serif}else{zh-serif},size:10.5pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",edge:left,space:5pt,en:false,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:weight,lang:if en{"en"}else{"zh"})
      set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:edge==left)
      if edge==left{c}else{align(edge,c)}
    })
  }
  let front-language(en:false)={
    let ttl=if en{en-title}else{cn-title}
    let abs=if en{en-abs}else{cn-abs}
    let kws=if en{en-kw}else{cn-kw}
    if has(ttl){row(ttl,size:22pt,font:if en{latin-serif}else{zh-strong},weight:if english and en{"bold"}else{"regular"},edge:center,space:12pt,en:en,sticky:true)}
    row(authors-row(en:en),size:14pt,font:if en{latin-serif}else{zh-serif},edge:center,en:en,sticky:true)
    let address=units-row(en:en)
    if has(address){row(if en{emph([(#address)])}else{[（#address）]},size:10.5pt,font:if en{latin-serif}else{zh-serif},edge:center,en:en,sticky:true)}
    if has(abs){row([#strong(if en{[Abstract: ]}else{[摘　要：]})#abs],size:9pt,font:if en{latin-serif}else{zh-kai},en:en)}
    if has(kws){row([#strong(if en{[Key words: ]}else{[关键词：]})#kws],size:9pt,font:if en{latin-serif}else{zh-kai},en:en)}
    if not en{
      let codes=()
      if has(g("clc")){codes.push([中图分类号：#g("clc")])}
      if has(g("document_code")){codes.push([文献标识码：#g("document_code")])}
      if codes.len()>0{row(codes.join(h(2em)),size:9pt)}
    }
  }
  let front={
    if has(g("article_number")){row([文章编号：#g("article_number")],size:7.5pt)}
    if english{
      front-language(en:true)
      if has(cn-title) or has(cn-abs) or has(cn-kw){front-language()}
    }else{
      front-language()
      if has(en-title) or has(en-abs) or has(en-kw){front-language(en:true)}
    }
  }
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let notes=()
  if has(g("received")){notes.push([收稿日期：#g("received")])}
  if has(g("revised")){notes.push([修订日期：#g("revised")])}
  if not meta.is_blind {
    if has(g("funding")){notes.push([基金项目：#g("funding")])}
    if has(g("funding_en")){notes.push([Supported by #g("funding_en")])}
    if has(g("correspondence")){notes.push([\* 通信联系人：#g("correspondence")])}
  }
  let footnotes()=if notes.len()>0{
    footnote(numbering:_=>[],notes.join(linebreak()))
    counter(footnote).update(0)
  }
  if has(s("body")){
    context {
      if oni-exceeds-page(front,columns:1){
        page(columns:1)[#footnotes()#front]
      }else{
        place(top,scope:"parent",float:true,front)
        footnotes()
      }
    }
  }else{
    set page(columns:1)
    footnotes()
    front
  }
  set heading(numbering:"1.1",supplement:if english{[Section]}else{[节]})
  show heading:set text(font:if english{latin-serif}else{zh-strong},size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt,weight:"regular")
  show heading.where(level:2):set text(size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false,leading:5.1pt,spacing:5.1pt)
  show heading:set block(sticky:true,above:7.8pt,below:7.8pt)
  show: oni-figures.with(translated:if english{(image:[图],table:[表])}else{(image:[Fig.],table:[Tab.])},layout:p=>{
    if p.above{p.captions;v(4pt);p.body}else{p.body;p.captions}
    if p.note!=none{p.note}
    p.footnotes
  })
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:if english{[Fig.]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if english{[Tab.]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:if english{latin-serif}else{zh-serif},size:9pt)
  show figure.caption:set align(center)
  show figure.caption:set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:if english{[Eq.]}else{[式]})
  s("body")
  if not meta.is_blind and has(s("acknowledgements")){row([#strong(if english{[Acknowledgments: ]}else{[致谢：]})#s("acknowledgements")],en:english)}
  if has(s("appendix")){
    let app-label = if english { [Appendix] } else { [附录] }
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  let tail={
    if has(s("bibliography")) or has(s("bib_manual")){
      row(if english{[References:]}else{[参考文献：]},font:if english{latin-serif}else{zh-strong},weight:"bold",sticky:true,en:english)
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      if has(s("bib_manual")){s("bib_manual")}
      oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:4pt)
    }
    if not meta.is_blind and (has(g("author_bio")) or has(s("author-photo"))){
      row([作者简介：],font:zh-strong,weight:"bold",sticky:true)
      if has(s("author-photo")){set figure(numbering:none,supplement:none);s("author-photo")}
      row(g("author_bio"),size:9pt)
    }
    if has(g("innovation")){row(if english{[Innovations:]}else{[文章创新点介绍：]},font:if english{latin-serif}else{zh-strong},weight:"bold",sticky:true,en:english);row(g("innovation"),en:english)}
  }
  if has(s("bibliography")) or has(s("bib_manual")) or (not meta.is_blind and (has(g("author_bio")) or has(s("author-photo")))) or has(g("innovation")){
    set page(columns:1)
    tail
  }
}
