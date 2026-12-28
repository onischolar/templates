#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let both-zh=meta.lang_code!="en" and slots.at("abstract",default:none) not in (none,[],[ ],"") and slots.at("abstract-zh",default:none) not in (none,[],[ ],"")
  let s(k)=if k=="abstract" and meta.lang_code!="en" and slots.at(k,default:none) in (none,[],[ ],""){slots.at("abstract-zh",default:none)}else{slots.at(k,default:none)}
  let has(v)=v not in (none,"",[],[ ],())
  let revision=g("stage")=="revision"
  let english=meta.lang_code=="en"
  let bilingual-charts=g("article_type")!="research" and not english
  let authors=if meta.is_blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(has).dedup()
  let translated-unit(u)=all-units.find(a=>a.name==u and has(a.at("name_en",default:none)))
  let author-names(en:false)=authors.map(a=>{
    let n=if en{a.at("name_en",default:none)}else{a.name}
    if en and english and not has(n){n=a.name}
    if not en and english and not has(a.at("name_en",default:none)){n=none}
    let inds=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(v=>v==u)+1))
    if has(n){[#n#if units.len()>1 and inds.len()>0{super(inds.join(","))}#if a.at("corresponding",default:false){super("**")}]}
  }).filter(has).join(if en{", "}else{"，"})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let eu=translated-unit(u)
    let name=if en{if eu!=none{eu.name_en}else if english{u}}else{if not english or eu!=none{u}}
    if has(name){[#if units.len()>1{str(i+1)+". "}#name]}
  }).filter(has).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:19mm,y:25.4mm),numbering:if revision{none}else{"1"},number-align:center+bottom,
    header:if revision{context {
      let pg=counter(page).get().first()
      set text(font:zh-serif,size:8pt)
      if pg==1{
        align(left,[http://www.pibb.ac.cn/])
        align(left,[#text(font:zh-strong,size:12pt,weight:"bold")[生物化学与生物物理进展] #text(font:latin-serif,size:9pt)[Progress in Biochemistry and Biophysics]])
      }else{
        grid(columns:(1fr,auto,1fr),align:(left,center,right),
          if calc.rem(pg,2)==0{str(pg)}else{[]},
          [#strong[生物化学与生物物理进展　Prog. Biochem. Biophys.]],
          if calc.rem(pg,2)==1{str(pg)}else{[]})
        line(length:100%,stroke:.5pt)
      }
    }}else{none},header-ascent:8pt)
  set text(font:if english{latin-serif}else{zh-serif},size:10.5pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:10.5pt * .25,spacing:10.5pt * .25,justify:true)
  let line(value,size:10.5pt,font:zh-serif,weight:"regular",edge:left,gap:5pt,sticky:false,en:false)=if has(value){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:font,size:size,weight:weight,lang:if en{"en"}else{"zh"})
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:edge==left)
      if edge==left{value}else{align(edge,value)}
    })
  }
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let note-list(en:false)={
    let n=()
    if not meta.is_blind {
      let fund=g(if en{"funding_en"}else{"funding"})
      let corr=g(if en{"correspondence_en"}else{"correspondence"})
      let other=g(if en{"other_info_en"}else{"other_info"})
      if has(fund){n.push(if en{[\* This work was supported by a grant from #fund]}else{[\* #fund]})}
      if has(corr){n.push(if en{[\*\* Corresponding author: #corr]}else{[\*\* 通讯联系人：#corr]})}
      if has(other){n.push(other)}
    }
    if has(g("received")){n.push(if en{[Received: #g("received")]}else{[收稿日期：#g("received")]})}
    if has(g("revised")){n.push(if en{[Revised: #g("revised")]}else{[修回日期：#g("revised")]})}
    if has(g("accepted")){n.push(if en{[Accepted: #g("accepted")]}else{[接受日期：#g("accepted")]})}
    if has(g("publication_date")){n.push(if en{[Available online: #g("publication_date")]}else{[发布日期：#g("publication_date")]})}
    n
  }
  let title-cn=if english{g("title_zh")}else{meta.title}
  let title-en=if english{meta.title}else{g("title_en")}
  let abs-cn=if english{s("abstract-zh")}else{s("abstract")}
  let abs-en=if english{s("abstract")}else{s("abstract-en")}
  let kw-cn=if english{g("keywords_zh")}else{meta.keywords_list.join("，")}
  let kw-en=if english{meta.keywords_list.join(", ")}else{meta.keywords_en_list.join(", ")}
  let has-cn=has(title-cn) or has(abs-cn) or has(kw-cn) or has(g("clc")) or note-list().len()>0
  let has-en=has(title-en) or has(abs-en) or has(kw-en) or has(s("graphical-abstract")) or note-list(en:true).len()>0
  let front(en:false)={
    let notes=note-list(en:en)
    if not revision and notes.len()>0{
      footnote(numbering:_=>[],notes.join(linebreak()))
      counter(footnote).update(0)
    }
    let the-title=if en{title-en}else{title-cn}
    if has(the-title){
      line([#the-title#if not meta.is_blind and has(g(if en{"funding_en"}else{"funding"})){super("*")}],size:if en{14pt}else{22pt},font:if en{latin-serif}else{zh-strong},weight:"bold",edge:center,gap:10pt,sticky:true,en:en)
    }
    line(author-names(en:en),size:if en{10.5pt}else{12pt},font:if en{latin-serif}else{zh-kai},edge:center,sticky:true,en:en)
    let addr=addresses(en:en)
    if has(addr){line(if en{[#emph[(#addr)]]}else{[（#addr）]},size:7.5pt,font:if en{latin-serif}else{zh-serif},edge:center,sticky:true,en:en)}
    if en and has(s("graphical-abstract")){
      set figure(numbering:none,supplement:none)
      line([#strong[Graphical abstract]],font:latin-serif,en:true,sticky:true)
      align(center,s("graphical-abstract"))
      counter(figure.where(kind:image)).update(0)
    }
    let abs=if en{abs-en}else{abs-cn}
    if has(abs){line([#strong(if en{[Abstract: ]}else{[摘　要：]})#abs],size:if en{10.5pt}else{9pt},font:if en{latin-serif}else{zh-serif},en:en)}
    if not en and both-zh{line([另填的中文摘要仍保留在原稿，请合并至主摘要后提交。],size:9pt,font:zh-serif)}
    let kw=if en{kw-en}else{kw-cn}
    if has(kw){line([#strong(if en{[Key words: ]}else{[关键词：]})#kw],size:if en{10.5pt}else{9pt},font:if en{latin-serif}else{zh-serif},en:en)}
    if not en and has(g("clc")){line([中图分类号：#g("clc")],size:9pt)}
    if revision and notes.len()>0{
      for n in notes{line(n,size:9pt,font:if en{latin-serif}else{zh-serif},en:en,gap:2pt)}
    }
  }
  let earlier=false
  let cover=if revision{s("response-to-reviewers")}else{s("submission-statement")}
  if not meta.is_blind and not revision and has(s("response-to-reviewers")){
    line([已填稿件修改说明，初投稿模式不排该栏；请切换修改稿阶段导出。],size:9pt)
  }
  if not meta.is_blind and revision and has(s("submission-statement")){
    line([已填投稿声明，修改稿模式不排该栏；请切换初投稿阶段导出。],size:9pt)
  }
  if not meta.is_blind and has(cover){
    page(header:none,footer:none,numbering:none)[
      #line(if revision{[稿件修改说明]}else{[投稿声明]},size:16pt,font:zh-strong,weight:"bold",edge:center,gap:8pt)
      #cover
      #counter(page).update(0)
    ]
  }
  if english and revision {
    if has-en{if earlier{pagebreak(weak:true)};front(en:true);earlier=true}
    if has-cn{front();earlier=true}
  } else {
    if has-cn{if earlier{pagebreak(weak:true)};front();earlier=true}
    if has-en{if earlier and not revision{pagebreak(weak:true)};front(en:true);earlier=true}
  }
  let has-tail=has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("bib_manual")) or has(s("acknowledgements")) or has(g("supplements"))
  if earlier and has-tail and not revision{pagebreak(weak:true)}
  set heading(numbering:"1.1",supplement:if english{[Section]}else{[节]})
  show heading:set text(font:if english{latin-serif}else{zh-strong},size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading:set block(above:5pt,below:5pt,sticky:true)
  show heading.where(level:1):set block(above:10.5pt * 1.25,below:10.5pt * 1.25)
  show heading.where(level:3):set text(font:if english{latin-serif}else{zh-serif},weight:"regular")
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    let captions = if bilingual-charts and p.translated!=none and p.caption!=none{
      block(width:100%,sticky:p.above,{
        align(center,text(font:latin-serif,size:9pt,weight:"bold",[
          #{show "图":[Fig.];show "表":[Table];p.number} #p.translated
        ]))
        p.caption
      })
    }else{p.captions}
    if p.above{captions;v(4pt);p.body}else{p.body;captions}
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:7.5pt,p.note)))}
    p.footnotes
  })
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:if bilingual-charts{[图]}else{[Fig.]})
  show figure.where(kind:table):set figure(supplement:if bilingual-charts{[表]}else{[Table]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:if bilingual-charts{zh-serif}else{latin-serif},size:9pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set table(align:left+top,inset:(x:4pt,top:3pt,bottom:6pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:if english{[Eq.]}else{[式]})
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){line([#strong(if english{[Acknowledgments: ]}else{[致谢：]})#s("acknowledgements")],font:if english{latin-serif}else{zh-serif},en:english)}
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
  if has(g("supplements")){line([#strong(if english{[Supplementary files: ]}else{[附件：]})#g("supplements")],en:english)}
  if has(s("bibliography")) or has(s("bib_manual")){
    line(if english{[References]}else{[参考文献]},size:10.5pt,font:if english{latin-serif}else{zh-strong},weight:"bold",sticky:true,en:english,edge:center)
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:4pt)
  }
}
